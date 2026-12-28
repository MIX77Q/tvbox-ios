# -*- coding: utf-8 -*-
"""XBPQ 规则引擎原型（Python，验证用）。运行：python xbpq_engine.py <rule.json> [detail|search]"""
import json
import re
import sys
import urllib.parse
import urllib.request

import xbpq_dsl

UA_MOBILE = ("Mozilla/5.0 (Linux; Android 12; Pixel 6) AppleWebKit/537.36 (KHTML, like Gecko) "
             "Chrome/120.0.0.0 Mobile Safari/537.36")
UA_PC = ("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) "
         "Chrome/120.0.0.0 Safari/537.36")
UA_IOS = ("Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) "
          "Version/16.6 Mobile/15E148 Safari/604.1")


def _ua(value):
    v = (value or "").strip()
    if v in ("MOBILE_UA", "手机", "移动"):
        return UA_MOBILE
    if v in ("PC_UA", "电脑"):
        return UA_PC
    if v in ("IOS_UA",):
        return UA_IOS
    return v or UA_MOBILE


def _decode(raw, encoding):
    enc = (encoding or "utf-8").strip().lower()
    for candidate in ([enc] if enc and enc != "utf-8" else []) + ["utf-8", "gb18030"]:
        try:
            return raw.decode("gb18030" if candidate.startswith("gb") else candidate)
        except Exception:
            continue
    return raw.decode("utf-8", "replace")


def _iri_to_uri(url):
    """把 URL 里的非 ASCII 字符百分号编码（保留已有的 %xx 与分隔符）。"""
    return urllib.parse.quote(url, safe=":/?#[]@!$&'()*+,;=%~-._")


def http_get(url, headers=None, encoding=None, method="GET", body=None, timeout=15):
    import ssl
    url = _iri_to_uri(url)
    req = urllib.request.Request(url, data=(body.encode("utf-8") if isinstance(body, str) else body), method=method)
    for k, v in (headers or {}).items():
        req.add_header(k, v)
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    with urllib.request.urlopen(req, timeout=timeout, context=ctx) as resp:
        raw = resp.read()
    return _decode(raw, encoding)


def urljoin(base, path):
    path = (path or "").strip()
    if not path:
        return ""
    if re.match(r"^https?://", path, re.I):
        return path
    return urllib.parse.urljoin(base if base.endswith("/") or "/" in base[8:] else base + "/", path)


class XBPQ(object):
    def __init__(self, rule):
        self.r = rule or {}
        self.home_url = self.get("主页url", "首页推荐链接", "网站地址", "url", "homeUrl", "分类url")
        if "分类url" in self.r and not self.get("主页url"):
            m = re.match(r"^(https?://[^/]+)", self.get("分类url"))
            if m:
                self.home_url = m.group(1) + "/"
        if not re.match(r"^https?://", self.home_url or ""):
            self.home_url = self.home_url or ""
        self.encoding = self.get("编码", default="utf-8")
        self.headers = self.parse_headers(self.get("请求头"))
        self.search_headers = self.parse_headers(self.get("搜索请求头") or self.get("请求头"))
        class_url = self.get("分类url", "分类链接", "分类页", "class_url", "cateUrl")
        self.flags = ""
        if ";;" in class_url:
            class_url, self.flags = class_url.split(";;", 1)
        self.first_page_url = ""
        m = re.match(r"^(.*?)\[(.*)\]$", class_url, re.S)
        if m and m.group(2).strip().startswith("http"):
            class_url, self.first_page_url = m.group(1), m.group(2).strip()
        self.class_url = class_url.strip()
        self.search_url = self.get("搜索url", "搜索链接")
        self.start_page = self._int(self.get("起始页", default="1"), 1)
        self.reverse = self.get("倒序", "倒序播放") in ("1", "是", "true") or (
            "d" in self.flags and "d0" not in self.flags)

    # ---- 基础 ----
    def get(self, *keys, **kw):
        default = kw.get("default", "")
        for k in keys:
            v = self.r.get(k)
            if isinstance(v, str) and v.strip() and v.strip() != "空":
                return v.strip()
            if isinstance(v, (int, float)):
                return str(v)
        return default

    @staticmethod
    def _int(s, d):
        try:
            return int(str(s).strip())
        except Exception:
            return d

    def parse_headers(self, spec):
        headers = {"User-Agent": UA_MOBILE}
        if self.home_url:
            headers["Referer"] = self.home_url.rstrip("/") + "/"
        spec = (spec or "").strip()
        if not spec:
            return headers
        for token in spec.split("#"):
            token = token.strip()
            if not token:
                continue
            if "$" not in token:
                if token in ("手机", "电脑", "MOBILE_UA", "PC_UA", "IOS_UA"):
                    headers["User-Agent"] = _ua(token)
                continue
            k, _, v = token.partition("$")
            k = k.strip()
            v = _ua(v) if k.lower() == "user-agent" else v.strip()
            if k.lower() == "user-agent":
                headers["User-Agent"] = _ua(v)
            else:
                headers[k] = v
        return headers

    def fetch(self, url, headers=None, encoding=None, method="GET", body=None):
        if not re.match(r"^https?://", url or ""):
            url = urljoin(self.home_url, url)
        return http_get(url, headers if headers is not None else self.headers, encoding or self.encoding, method, body)

    # ---- 分类 ----
    def parse_categories(self):
        raw = self.get("分类")
        raw = raw or self.get("分类名称")
        return _parse_pairs(raw, "分类值" if "$" not in (raw or "") else "")

    def home(self):
        cats = self.parse_categories()
        out = []
        for name, tid in cats:
            if name and tid:
                out.append({"type_id": tid, "type_name": name})
        return {"class": out, "filters": self.parse_filters(), "list": []}

    def parse_filters(self):
        f = self.r.get("筛选")
        if isinstance(f, dict) and f:
            return f
        # 旧版：类型/剧情/地区/语言/年份/字母/排序 + 对应“值”
        cats = self.parse_categories()
        filters = {}
        groups = [
            ("class", "类型", "类型值"), ("area", "地区", "地区值"), ("lang", "语言", "语言值"),
            ("year", "年份", "年份值"), ("letter", "字母", "字母值"), ("by", "排序", "排序值"),
        ]
        for idx, (name, tid) in enumerate(cats):
            groups_out = []
            for key, fname, fvalkey in groups:
                raw = self.get(fname)
                if not raw:
                    continue
                vals = self.get(fvalkey)
                seg = raw.split("||")[idx] if len(raw.split("||")) > idx else raw.split("||")[0]
                vseg = vals.split("||")[idx] if len(vals.split("||")) > idx else (vals.split("||")[0] if vals else "*")
                options = self._expand_options(fname, seg, vseg)
                if options:
                    groups_out.append({"key": key, "name": fname, "value": options})
            if groups_out:
                filters[tid] = groups_out
        return filters

    @staticmethod
    def _expand_options(fname, seg, vseg):
        names = [x.strip() for x in seg.split("&") if x.strip()]
        values = [x.strip() for x in (vseg or "*").split("&")]
        if len(values) == 1 and values[0] in ("*", "") and fname == "年份" and len(names) == 1 and "-" in names[0]:
            a, _, b = names[0].partition("-")
            if a.isdigit() and b.isdigit():
                names = [str(y) for y in range(int(a), int(b) + 1)]
                values = ["*"] * len(names)
        out = [{"n": "全部", "v": ""}]
        for i, n in enumerate(names):
            v = values[i] if i < len(values) else "*"
            if v in ("*", ""):
                v = n
            out.append({"n": n, "v": v})
        return out

    def fill_vars(self, template, cateId="", pg=1, ext=None, wd=None):
        ext = ext or {}
        real_pg = pg + self.start_page - 1
        url = template
        repl = {
            "{cateId}": cateId or "", "{catePg}": str(real_pg), "{pg}": str(real_pg),
            "{area}": ext.get("area", ""), "{by}": ext.get("by", ""), "{class}": ext.get("class", ""),
            "{lang}": ext.get("lang", ""), "{letter}": ext.get("letter", ""), "{year}": ext.get("year", ""),
            "{wd}": urllib.parse.quote(wd or "") if wd is not None else "",
        }
        for k, v in repl.items():
            url = url.replace(k, v)
        return url

    def fill_template(self, template, cateId="", pg=1, ext=None, wd=None):
        if pg == 1 and self.first_page_url and cateId:
            template = self.first_page_url
        return urljoin(self.home_url, self.fill_vars(template, cateId, pg, ext, wd))

    def category(self, tid, pg=1, ext=None):
        url = self.fill_template(self.class_url, tid, pg, ext)
        page = self.fetch(url)
        return self.parse_list(page, pg)

    def parse_list(self, page, pg=1):
        content = page
        second = self.get("二次截取")
        if second:
            got = xbpq_dsl.sub_extract_all(page, second)
            content = got[0] if got else page
        items = xbpq_dsl.sub_extract_all(content, self.get("数组") or "/voddetail&&</a>")
        vods = []
        for item in items:
            if not item or item == "不要":
                continue
            title = xbpq_dsl.eval_field(self.get("标题", default='title="&&"'), item, page=page)
            if not title:
                title = xbpq_dsl.eval_field('alt="&&"', item, page=page)
            pic = xbpq_dsl.eval_field(self.get("图片", default='data-original="&&"'), item, page=page)
            if not pic:
                pic = xbpq_dsl.eval_field('data-src="&&"', item, page=page) or xbpq_dsl.eval_field('src="&&"', item, page=page)
            remarks = xbpq_dsl.eval_field(self.get("副标题"), item, page=page)
            link = xbpq_dsl.eval_field(self.get("链接", default='href="&&"'), item, page=page)
            if not title and not link:
                continue
            detail_url = urljoin(self.home_url, (self.get("链接前缀") + link + self.get("链接后缀")).strip() if link else "")
            vods.append({"vod_id": detail_url or link, "vod_name": title, "vod_pic": pic, "vod_remarks": remarks})
        pagecount = 999 if vods else 1
        return {"page": pg, "pagecount": pagecount, "limit": len(vods), "total": len(vods), "list": vods}

    # ---- 详情 ----
    def detail(self, vod_url):
        page = self.fetch(vod_url)
        d = {"vod_id": vod_url}

        def field(*keys, default=""):
            value = xbpq_dsl.eval_field(self.get(*keys, default=default), page, page=page)
            return re.sub(r"\s+", " ", value).strip()

        d["vod_name"] = field("标题", default="<h1&&</h1>") or self._title_tag(page)
        d["vod_pic"] = field("图片", default='data-original="&&"') or field(default='data-src="&&"') or field(default='src="&&"')
        content = xbpq_dsl.eval_field(self.get("简介"), page, page=page).strip()
        content = re.sub(r"<[^>]+>", " ", content)
        d["vod_content"] = re.sub(r"\s+", " ", content).strip()
        d["vod_actor"] = field("主演", "演员")
        d["vod_director"] = field("导演")
        d["vod_year"] = field("影片年代", "年份")
        d["vod_area"] = field("影片地区", "地区")
        d["type_name"] = field("影片类型", "类型")

        lines = self._extract_lines(page)
        d["vod_play_from"] = "$$$".join(l[0] for l in lines)
        d["vod_play_url"] = "$$$".join(l[1] for l in lines)
        return {"list": [d]}

    @staticmethod
    def _title_tag(page):
        m = re.search(r"<title>([^<]*)</title>", page)
        return m.group(1).strip() if m else ""


    def _extract_lines(self, page):
        line_second = self.get("线路二次截取")
        line_scope = page
        if line_second:
            got = xbpq_dsl.sub_extract_all(page, line_second)
            line_scope = got[0] if got else page
        line_rule = self.get("线路数组")
        if line_rule:
            line_blocks = [x for x in xbpq_dsl.sub_extract_all(line_scope, line_rule) if x and x != "不要"]
        else:
            line_blocks = [line_scope]
        play_second = self.get("播放二次截取")
        array_rule = self.get("播放数组")
        list_rule = self.get("播放列表") or "<a&&/a>"
        title_rule = self.get("播放标题", default=">&&<")
        link_rule = self.get("播放链接", default='href="&&"')
        line_title_rule = self.get("线路标题")
        reverse_all = self.reverse
        if self.get("倒序") == "0":
            reverse_all = False
        def containers_of(scope):
            if array_rule:
                got2 = [x for x in xbpq_dsl.sub_extract_all(scope, array_rule) if x and x != "不要"]
                return got2 if got2 else [scope]
            return [scope]

        page_scope = page
        if play_second:
            got_page = xbpq_dsl.sub_extract_all(page, play_second)
            if got_page:
                page_scope = got_page[0]
        page_containers = containers_of(page_scope)

        def eps_of(containers):
            result = []
            for container in containers:
                for ep in xbpq_dsl.sub_extract_all(container, list_rule):
                    if not ep or ep == "不要":
                        continue
                    name = xbpq_dsl.eval_field(title_rule, ep, page=page)
                    link = xbpq_dsl.eval_field(link_rule, ep, page=page)
                    if not link:
                        continue
                    name = name or ("第%d集" % (len(result) + 1))
                    result.append((name.replace("$", " ").replace("#", " "), link))
            return result

        lines = []
        for idx, block in enumerate(line_blocks):
            line_title = xbpq_dsl.eval_field(line_title_rule, block, ctx={"idx": idx}, page=page) if line_title_rule else ""
            if not line_title and line_rule:
                line_title = re.sub(r"<[^>]+>", "", block).strip()[:20]
            scope = block
            if play_second:
                got = xbpq_dsl.sub_extract_all(block, play_second)
                scope = got[0] if got else block
            eps = eps_of(containers_of(scope))
            if not eps:
                # 线路数组只取到了线路名（如 <span>蓝光1</span>），剧集在整页的播放数组容器里：
                # 只保留真正含剧集的容器，再按线路序号对应
                ep_containers = [c for c in page_containers if eps_of([c])]
                if len(ep_containers) == len(line_blocks):
                    eps = eps_of([ep_containers[idx]])
                elif len(line_blocks) == 1 and ep_containers:
                    eps = eps_of(ep_containers)
            if not eps:
                continue
            if reverse_all:
                eps.reverse()
            name = line_title or ("线路%d" % (len(lines) + 1))
            lines.append((name.replace("$", " ").replace("#", " "), "#".join("%s$%s" % (n, u) for n, u in eps)))
        return lines

    # ---- 播放 ----
    def play(self, flag, ep_id):
        jump_rule = self.get("跳转播放链接")
        if jump_rule:
            page = self.fetch(ep_id)
            url = xbpq_dsl.eval_field(jump_rule, page, page=page)
            if url:
                return {"parse": 0 if re.search(r"\.(m3u8|mp4|flv)", url, re.I) else 1, "url": url,
                        "header": json.dumps(self.headers)}
        final = ep_id if re.match(r"^https?://", ep_id or "") else urljoin(self.home_url, ep_id)
        direct = bool(re.search(r"\.(m3u8|mp4|flv|mkv|ts)(\?|$)", final, re.I))
        return {"parse": 0 if direct else 1, "url": final, "header": json.dumps(self.headers)}

    # ---- 搜索 ----
    def search(self, wd, pg=1):
        if not self.search_url:
            return {"page": pg, "pagecount": 1, "limit": 0, "total": 0, "list": []}
        raw = self.search_url
        method, body = "GET", None
        if ";post" in raw:
            base, _, rest = raw.partition(";post;")
            if not rest:
                base, _, rest = raw.partition(";post")
            method = "POST"
            url = self.fill_template(base, pg=pg, wd=wd)
            body = self.fill_vars(rest, pg=pg, wd=wd)
        else:
            url = self.fill_template(raw, pg=pg, wd=wd)
        page = self.fetch(url, headers=self.search_headers, method=method, body=body)
        self._last_search_url = url
        content = page
        second = self.get("搜索二次截取")
        if second:
            got = xbpq_dsl.sub_extract_all(page, second)
            content = got[0] if got else page
        array_rule = self.get("搜索数组") or self.get("数组") or "/voddetail&&</a>"
        items = xbpq_dsl.sub_extract_all(content, array_rule)
        vods = []
        for item in items:
            if not item or item == "不要":
                continue
            title = xbpq_dsl.eval_field(self.get("搜索标题") or self.get("标题", default='title="&&"'), item, page=page)
            pic = xbpq_dsl.eval_field(self.get("搜索图片") or self.get("图片", default='data-original="&&"'), item, page=page)
            remarks = xbpq_dsl.eval_field(self.get("搜索副标题") or self.get("副标题"), item, page=page)
            link = xbpq_dsl.eval_field(self.get("搜索链接") or self.get("链接", default='href="&&"'), item, page=page)
            if not title and not link:
                continue
            detail_url = urljoin(self.home_url, link)
            vods.append({"vod_id": detail_url or link, "vod_name": title, "vod_pic": pic, "vod_remarks": remarks})
        return {"page": pg, "pagecount": 999 if vods else 1, "limit": len(vods), "total": len(vods), "list": vods}


def _parse_pairs(raw, value_hint=""):
    """解析 `名称$值#名称$值` 或 `名称$1&2` 这类分类定义。"""
    out = []
    for part in (raw or "").split("#"):
        part = part.strip()
        if not part:
            continue
        if "$" in part:
            name, _, val = part.partition("$")
            out.append((name.strip(), val.strip()))
        elif value_hint:
            out.append((part, part))
    return out


if __name__ == "__main__":
    rule_path = sys.argv[1]
    mode = sys.argv[2] if len(sys.argv) > 2 else "list"
    rule = json.load(open(rule_path, encoding="utf-8"))
    eng = XBPQ(rule)
    home = eng.home()
    print("CLASS:", json.dumps(home["class"], ensure_ascii=False)[:200])
    print("FILTER keys:", list(home["filters"].keys())[:3])
    cat = home["class"][0] if home["class"] else {"type_id": "1"}
    lst = []
    if mode in ("list", "detail", "all"):
        url = eng.fill_template(eng.class_url, cat["type_id"], 1)
        try:
            page = eng.fetch(url)
            print("PAGE len=%d url=%s" % (len(page), url[:110]))
            lst = eng.parse_list(page, 1)["list"]
            print("CATEGORY list=%d first=%s" % (len(lst), json.dumps(lst[0], ensure_ascii=False)[:220] if lst else "EMPTY"))
        except Exception as exc:
            print("CATEGORY fail:", type(exc).__name__, str(exc)[:120], "url=", url[:120])
    if mode in ("detail", "all") and lst:
        try:
            det = eng.detail(lst[0]["vod_id"])
            v = det["list"][0]
            print("DETAIL name=%s from=%s" % (v.get("vod_name"), v.get("vod_play_from", "")[:70]))
            print("       url=%s" % v.get("vod_play_url", "")[:150])
            groups = v.get("vod_play_url", "").split("$$$")
            if groups and groups[0]:
                first = groups[0].split("#")[0]
                name, _, ep = first.partition("$")
                p = eng.play("", ep)
                print("PLAY  ep=%s -> %s" % (name, json.dumps(p, ensure_ascii=False)[:220]))
        except Exception as exc:
            print("DETAIL fail:", type(exc).__name__, str(exc)[:140])
    if mode in ("search", "all"):
        try:
            sres = eng.search("庆余年", 1)
            print("SEARCH list=%d first=%s" % (len(sres["list"]), json.dumps(sres["list"][0], ensure_ascii=False)[:200] if sres["list"] else "EMPTY"))
        except Exception as exc:
            print("SEARCH fail:", type(exc).__name__, str(exc)[:140])
