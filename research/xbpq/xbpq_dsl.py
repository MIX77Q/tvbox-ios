# -*- coding: utf-8 -*-
"""XBPQ 规则引擎的 Python 原型（用于验证 DSL 语义，之后逐行移植到 Swift XBPQEngine）。

DSL 概览（依据 XBPQ 规则文档与真实规则文件反推）：
  - 字段规则用 `+` 拼接多段：字面量、`前缀&&后缀` 截取、`/regex/` 正则、`Base64(...)`/`urlDecode(...)`/`md5(...)` 变换
  - `&&`（或 `$$`）表示“取两者之间的内容”，支持 `*`（非 > 通配）、`**`（任意通配）
  - 规则末尾的 `[替换:a>>b#c>>d]`、`[包含:]`、`[不包含:]`、`[排序:]`、`[含序号:]`、`[不含序号:]` 为集合级修饰
  - 转义：`\+` `\(` `\)` `\[` `\]` `\*` `\&` `\#` 表示字面字符
"""
import base64
import hashlib
import re
import urllib.parse

# 占位符，避免转义字符被后续分隔逻辑误伤
_PH = {
    r"\+": "\uE001", r"\(": "\uE002", r"\)": "\uE003", r"\[": "\uE004", r"\]": "\uE005",
    r"\*": "\uE006", r"\&": "\uE007", r"\#": "\uE008",
}
_RESTORE = {v: k[1:] for k, v in _PH.items()}


def _protect(s):
    for k, v in _PH.items():
        s = s.replace(k, v)
    return s


def _restore(s):
    for k, v in _RESTORE.items():
        s = s.replace(k, v)
    return s


def _split_top(text, seps, protect_brackets=True):
    """按顶层分隔符切分（忽略 [] / () 内部的分隔符）。"""
    parts, buf, depth_b, depth_p = [], [], 0, 0
    i = 0
    while i < len(text):
        ch = text[i]
        if ch == "[":
            depth_b += 1
        elif ch == "]":
            depth_b = max(0, depth_b - 1)
        elif ch == "(":
            depth_p += 1
        elif ch == ")":
            depth_p = max(0, depth_p - 1)
        if depth_b == 0 and depth_p == 0 and any(text.startswith(s, i) for s in seps):
            for s in seps:
                if text.startswith(s, i):
                    parts.append("".join(buf)); buf = []; i += len(s); break
            continue
        buf.append(ch); i += 1
    parts.append("".join(buf))
    return parts


def _regex_escape(text):
    return re.sub(r"([\\^$.*+?()\[\]{}|/])", r"\\\1", text)


def _pattern_to_regex(pattern, greedy_any=False):
    """把 XBPQ 截取模式转为正则：`**` → [\s\S]*?，`*` → [^>]*?，其余转义。"""
    out, i = [], 0
    while i < len(pattern):
        if pattern.startswith("**", i):
            out.append(r"[\s\S]*?"); i += 2; continue
        ch = pattern[i]
        if ch == "*":
            out.append(r"[^>]*?"); i += 1; continue
        out.append(_regex_escape(ch)); i += 1
    return "".join(out)


_MOD_RE = re.compile(r"\[(替换|包含|不包含|排序|含序号|不含序号)[:：]([^\]]*)\]")


def _take_modifiers(text):
    mods = []
    def repl(m):
        mods.append((m.group(1), m.group(2)))
        return ""
    cleaned = _MOD_RE.sub(repl, text)
    return cleaned, mods


def _apply_seq_filter(items, spec, keep=True):
    """序号筛选：1#9-11 表示保留/去掉第 1 与 9..11 项（1 起始）。"""
    wanted = set()
    for part in spec.split("#"):
        part = part.strip()
        if not part:
            continue
        if "-" in part:
            a, _, b = part.partition("-")
            try:
                for n in range(int(a), int(b) + 1):
                    wanted.add(n)
            except ValueError:
                pass
        else:
            try:
                wanted.add(int(part))
            except ValueError:
                pass
    out = []
    for idx, item in enumerate(items, 1):
        if (idx in wanted) == keep:
            out.append(item)
    return out


def _apply_modifiers(items, mods):
    for name, arg in mods:
        if name == "替换":
            pairs = []
            for seg in arg.split("#"):
                if ">>" in seg:
                    a, _, b = seg.partition(">>")
                    pairs.append((a, b))
            items = [(_replace_pairs(x, pairs) if pairs else x) for x in items]
        elif name == "包含":
            keys = [k for k in arg.split("#") if k]
            items = [x for x in items if any(k in x for k in keys)]
        elif name == "不包含":
            keys = [k for k in arg.split("#") if k]
            items = [x for x in items if not any(k in x for k in keys)]
        elif name == "排序":
            order = [x.strip() for x in re.split(r"[>#]", arg) if x.strip()]
            def rank(item):
                for i, key in enumerate(order):
                    if key in item:
                        return i
                return len(order)
            items = sorted(items, key=rank)
        elif name == "含序号":
            items = _apply_seq_filter(items, arg, keep=True)
        elif name == "不含序号":
            items = _apply_seq_filter(items, arg, keep=False)
    return items


def _replace_pairs(text, pairs):
    for a, b in pairs:
        text = text.replace(a, b)
    return text


def sub_extract_all(content, rule):
    """集合级截取：返回匹配项列表（每项追加 `<序号>N`）。"""
    rule = (rule or "").strip()
    if not rule or rule in ("整页", "空$$空", "空"):
        return [content] if rule == "整页" else ([content] if not rule else [])
    rule = _protect(rule)
    rule = rule.replace("$$", "&&")
    if "&&" not in rule and "[" not in rule:
        return [rule]  # 固定值
    # 先剥离尾部修饰
    rule_clean, mods = _take_modifiers(rule)
    if "&&" not in rule_clean:
        if rule_clean:
            items = [rule_clean] if not mods else [content]
            return [_restore(x) for x in _apply_modifiers(items, mods)]
        return [content]
    left, right = rule_clean.split("&&", 1)
    # 截取到末尾 / 从头截取
    if right.startswith("[") or right.startswith("整页"):
        pass
    if right.endswith("整页") and right == "整页":
        right = ""
    if left == "整页":
        left = ""
    # 数值区间截取
    if re.fullmatch(r"-?\d+", left) and re.fullmatch(r"-?\d+", right):
        a = int(left); b = int(right)
        start = len(content) - abs(a) if a < 0 else a - 1
        end = len(content) - abs(b) + 1 if b < 0 else b
        return [_restore(content[max(0, start):max(0, end)])]
    regex = re.compile(_pattern_to_regex(left) + r"([\s\S]*?)" + _pattern_to_regex(right))
    items = []
    for idx, m in enumerate(regex.finditer(content), 1):
        text = m.group(1)
        items.append(text)
    items = _apply_modifiers(items, mods)
    return [_restore(x) for x in items]


def _url_decode(s):
    try:
        return urllib.parse.unquote(s)
    except Exception:
        return s


def _base64_decode(s):
    s = s.strip()
    if not s:
        return ""
    pad = "=" * (-len(s) % 4)
    for decoder in (base64.b64decode, base64.urlsafe_b64decode):
        try:
            raw = decoder(s + pad)
            try:
                return raw.decode("utf-8")
            except UnicodeDecodeError:
                return raw.decode("gb18030", "replace")
        except Exception:
            continue
    return ""


_TRANSFORMS = {
    "urlDecode": _url_decode,
    "URLDecode": _url_decode,
    "Base64": _base64_decode,
    "base64": _base64_decode,
    "md5": lambda s: hashlib.md5(s.encode("utf-8")).hexdigest(),
    "MD5": lambda s: hashlib.md5(s.encode("utf-8")).hexdigest(),
    "时间戳": None,
}


def extract_one(content, rule, ctx=None):
    """字段级：单值提取。"""
    rule = (rule or "").strip()
    if not rule:
        return ""
    rule = _protect(rule)
    # 形如 Base64(...) / urlDecode(...) 的顶层变换
    if "&&" not in rule and "$$" not in rule:
        m = re.fullmatch(r"([A-Za-z]+)\((.*)\)", rule, re.S)
        if m and m.group(1) in _TRANSFORMS:
            inner = extract_one(content, m.group(2), ctx)
            fn = _TRANSFORMS[m.group(1)]
            if fn is not None:
                return fn(inner)
        m = re.fullmatch(r"Base64", rule)
        if m:
            return _base64_decode(content)
        if rule == "时间戳":
            import time
            return str(int(time.time() * 1000))
    items = sub_extract_all(content, rule)
    return items[0] if items else ""


def eval_field(rule, content, ctx=None, fetch=None, page=None):
    """按 `+` 拼接求值一条字段规则（标题/图片/链接/简介…）。

    page 为当前列表/详情页完整 HTML：`/regex/` 片段先在 item 内容里找，找不到再到整页里找，
    这样像 "链接": "/detail/+/&&\"" 可以复用 数组 截取掉的路径前缀。
    """
    rule = (rule or "").strip()
    if not rule or not content and "&&" not in rule and "url:" not in rule:
        return ""
    protected = _protect(rule)
    parts = _split_top(protected, ["+"])
    out = []
    for part in parts:
        part = part.strip()
        if not part:
            continue
        if part.startswith("url:"):
            sub = _restore(part[4:])
            if fetch is not None and sub:
                try:
                    out.append(fetch(sub))
                except Exception:
                    pass
            continue
        m = re.fullmatch(r"/[^/]+/", part)
        if m and "&&" not in part:
            try:
                # `/detail/` 这类片段：只去掉开头的 `/`，匹配结果自带结尾的 `/`（规则作者依赖它拼链接）
                expr = part[1:]
                mm = re.search(expr, content) or (re.search(expr, page) if page else None)
                if mm:
                    out.append(mm.group(1) if mm.groups() else mm.group(0))
            except Exception:
                pass
            continue
        if "&&" in part or "$$" in part or part.startswith("var ") or re.fullmatch(r"[A-Za-z]+\(.*\)", part, re.S):
            val = part
            if val.startswith("var "):
                val = val[4:]
                # var 名称后紧跟的匹配模式（如 var player_*url":"）直接用于截取
            out.append(extract_one(content, val, ctx))
        else:
            out.append(_restore(part))
    return _restore("".join(out))
