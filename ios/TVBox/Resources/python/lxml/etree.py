# -*- coding: utf-8 -*-
"""lxml.etree 的纯 Python 兼容子集。

只覆盖电视盒子 Python 蜘蛛实际用到的能力：

  * etree.HTML / HTMLParser / tostring / fromstring / parse
  * 元素：tag / attrib / text / tail / get() / xpath() / itertext() / text_content()
          iter() / getparent() / getchildren() / find() / findall() / findtext()
  * XPath 子集：
      - 路径：/ // . .. @attr text() *，轴 child / descendant / self / parent / attribute
      - 谓词：[@a="v"]、[contains(@class,"x")]、[contains(text(),"x")]、
              [not(self::label)]、[.//img and .//a]、[3]、[last()]
      - 运算：= != < > <= >=、and / or、| 联合、$var 变量
      - 函数：contains / starts-with / ends-with / string / concat / normalize-space /
              substring / substring-before / substring-after / string-length /
              position / last / count / name / local-name / not / boolean / number /
              round / floor / ceiling / sum / translate / lower-case / upper-case

未实现的 XPath 语法会抛 XPathError（ValueError 的子类）。
"""

import re as _re
from html.parser import HTMLParser as _StdHTMLParser

__all__ = [
    "HTML", "HTMLParser", "tostring", "fromstring", "parse",
    "Element", "XPathError", "strip_tags",
]


class XPathError(ValueError):
    """XPath 解析或求值失败。"""


# ---------------------------------------------------------------------------
# 节点
# ---------------------------------------------------------------------------

class _Text(object):
    __slots__ = ("text", "parent")

    def __init__(self, text, parent=None):
        self.text = text
        self.parent = parent

    def __repr__(self):
        return "text(%r)" % (self.text[:40],)


class _Attr(object):
    """属性节点：保留 owner 以便并集 `|` 去重，对字符串运算透明。"""

    __slots__ = ("value", "owner", "name")

    def __init__(self, value, owner=None, name=""):
        self.value = value
        self.owner = owner
        self.name = name

    def __repr__(self):
        return "attr(%s=%r)" % (self.name, self.value)


class Element(object):
    """lxml 风格的 HTML 元素节点。`#document` 是虚拟文档根。"""

    __slots__ = ("tag", "attrib", "text", "tail", "children", "parent")

    def __init__(self, tag, attrib=None, parent=None):
        self.tag = tag
        self.attrib = dict(attrib) if attrib else {}
        self.text = None
        self.tail = None
        self.children = []
        self.parent = parent

    # --- 属性 ---
    def get(self, key, default=None):
        return self.attrib.get(key, default)

    def set(self, key, value):
        self.attrib[key] = value

    def keys(self):
        return self.attrib.keys()

    def values(self):
        return self.attrib.values()

    def items(self):
        return self.attrib.items()

    # --- 子节点 ---
    def __len__(self):
        return len(self.children)

    def __iter__(self):
        return iter(self.children)

    def __getitem__(self, index):
        return self.children[index]

    def __bool__(self):
        return True

    __nonzero__ = __bool__

    def __repr__(self):
        return "<Element %s at 0x%x>" % (self.tag, id(self))

    def getparent(self):
        parent = self.parent
        if parent is None or parent.tag == "#document":
            return None
        return parent

    def getchildren(self):
        return list(self.children)

    def iter(self, tag=None):
        if tag is None or tag == "*" or self.tag == tag:
            yield self
        for child in self.children:
            for node in child.iter(tag):
                yield node

    def itertext(self):
        if self.text:
            yield self.text
        for child in self.children:
            for piece in child.itertext():
                yield piece
            if child.tail:
                yield child.tail

    def text_content(self):
        return "".join(self.itertext())

    # --- 文档 ---
    def _document(self):
        node = self
        while node.parent is not None:
            node = node.parent
        return node

    # --- XPath ---
    def xpath(self, expr, **variables):
        doc = self._document()
        ctx = _Ctx(self, 1, 1, doc, variables)
        try:
            tree = _parse_xpath(expr)
        except XPathError:
            raise
        except Exception as exc:  # 解析器内部错误统一成 XPathError
            raise XPathError("invalid xpath: %s (%s)" % (expr, exc))
        result = _evaluate(tree, ctx)
        return _convert_result(result)

    # --- ElementTree 风格查询（内部转 XPath） ---
    def _finder_expr(self, path):
        if path.startswith(("/", ".", "(")):
            return path
        return ".//" + path

    def findall(self, path):
        try:
            return [x for x in self.xpath(self._finder_expr(path)) if isinstance(x, Element)]
        except XPathError:
            return []

    def find(self, path):
        items = self.findall(path)
        return items[0] if items else None

    def findtext(self, path, default=None):
        node = self.find(path)
        if node is None:
            return default
        return node.text_content()

    def getroottree(self):
        return _ElementTree(self._document())


class _ElementTree(object):
    def __init__(self, doc):
        self._doc = doc

    def getroot(self):
        for child in self._doc.children:
            if isinstance(child, Element):
                return child
        return None

    def xpath(self, expr, **variables):
        root = self.getroot()
        if root is None:
            return []
        return root.xpath(expr, **variables)


# ---------------------------------------------------------------------------
# HTML 解析
# ---------------------------------------------------------------------------

_VOID_TAGS = frozenset((
    "area", "base", "br", "col", "embed", "hr", "img", "input",
    "link", "meta", "param", "source", "track", "wbr",
))

# 打开这些标签时，如果栈顶是其中的同名/相关标签，先隐式闭合
_AUTO_CLOSE = {
    "p": ("p",),
    "li": ("li",),
    "dt": ("dt", "dd"),
    "dd": ("dt", "dd"),
    "option": ("option",),
    "optgroup": ("option", "optgroup"),
    "tr": ("tr", "td", "th"),
    "td": ("td", "th"),
    "th": ("td", "th"),
    "thead": ("thead", "tbody", "tfoot", "tr", "td", "th"),
    "tbody": ("thead", "tbody", "tfoot", "tr", "td", "th"),
    "tfoot": ("thead", "tbody", "tfoot", "tr", "td", "th"),
}


class _TreeBuilder(_StdHTMLParser):
    def __init__(self):
        _StdHTMLParser.__init__(self, convert_charrefs=True)
        self.doc = Element("#document")
        self.stack = [self.doc]

    # -- 内部 --
    def _append(self, el):
        parent = self.stack[-1]
        el.parent = parent
        parent.children.append(el)

    def _append_text(self, data):
        if not data:
            return
        current = self.stack[-1]
        if current.children:
            last = current.children[-1]
            last.tail = (last.tail or "") + data
        else:
            current.text = (current.text or "") + data

    def _auto_close(self, tag):
        closes = _AUTO_CLOSE.get(tag)
        if not closes:
            return
        while len(self.stack) > 1 and self.stack[-1].tag in closes:
            self.stack.pop()

    # -- HTMLParser 回调 --
    def handle_starttag(self, tag, attrs):
        tag = tag.lower()
        self._auto_close(tag)
        attrib = {}
        for name, value in attrs:
            if name is None:
                continue
            key = name.lower()
            if key not in attrib:
                attrib[key] = "" if value is None else value
        el = Element(tag, attrib)
        self._append(el)
        if tag not in _VOID_TAGS:
            self.stack.append(el)

    def handle_startendtag(self, tag, attrs):
        tag = tag.lower()
        self._auto_close(tag)
        attrib = {}
        for name, value in attrs:
            if name is None:
                continue
            key = name.lower()
            if key not in attrib:
                attrib[key] = "" if value is None else value
        el = Element(tag, attrib)
        self._append(el)

    def handle_endtag(self, tag):
        tag = tag.lower()
        for idx in range(len(self.stack) - 1, 0, -1):
            if self.stack[idx].tag == tag:
                del self.stack[idx:]
                return

    def handle_data(self, data):
        self._append_text(data)


def _decode_source(data, encoding=None):
    if isinstance(data, str):
        return data
    raw = bytes(data)
    if raw.startswith(b"\xef\xbb\xbf"):
        raw = raw[3:]
    if encoding:
        try:
            return raw.decode(encoding, "replace")
        except (LookupError, TypeError):
            pass
    head = raw[:4096].decode("ascii", "ignore")
    match = _re.search(r"""charset\s*=\s*["']?\s*([\w-]+)""", head, _re.I)
    candidates = []
    if match:
        candidates.append(match.group(1))
    candidates.append("utf-8")
    candidates.append("gb18030")
    for enc in candidates:
        try:
            return raw.decode(enc, "strict")
        except (UnicodeDecodeError, LookupError):
            continue
    return raw.decode("utf-8", "replace")


def _build_document(text):
    builder = _TreeBuilder()
    try:
        builder.feed(text)
        builder.close()
    except Exception:
        # HTMLParser 对极端畸形页面可能抛错；保留已解析部分
        pass
    doc = builder.doc
    return doc


def _wrap_root(doc):
    """把解析结果整理成 lxml 风格的根元素（html）。"""
    top = [c for c in doc.children if isinstance(c, Element)]
    if len(top) == 1 and top[0].tag == "html":
        root = top[0]
        root.parent = doc
        doc.children = [root]
        doc.text = None
        return root
    root = Element("html", {}, doc)
    body = Element("body", {}, root)
    root.children.append(body)
    for el in top:
        el.parent = body
        body.children.append(el)
    doc.children = [root]
    doc.text = None
    return root


class HTMLParser(object):
    """占位解析器配置对象，对应 lxml.etree.HTMLParser。"""

    def __init__(self, encoding=None, recover=True, remove_blank_text=False, **kwargs):
        self.encoding = encoding
        self.recover = recover
        self.remove_blank_text = remove_blank_text
        self.options = kwargs


def HTML(text, parser=None, base_url=None):
    """解析 HTML 字符串或字节串，返回根元素（html）。"""
    encoding = getattr(parser, "encoding", None) if parser is not None else None
    source = _decode_source(text if text is not None else b"", encoding)
    doc = _build_document(source)
    return _wrap_root(doc)


def fromstring(text, parser=None, base_url=None):
    return HTML(text, parser=parser, base_url=base_url)


def parse(source, parser=None, base_url=None):
    """source 可以是路径、文件对象或 URL 字符串；不支持 URL。"""
    if hasattr(source, "read"):
        data = source.read()
    else:
        with open(source, "rb") as handle:
            data = handle.read()
    return _ElementTree(HTML(data, parser=parser, base_url=base_url)._document())


# ---------------------------------------------------------------------------
# 序列化
# ---------------------------------------------------------------------------

def _escape_text(value):
    return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def _escape_attr(value):
    return (value.replace("&", "&amp;").replace('"', "&quot;")
            .replace("<", "&lt;").replace(">", "&gt;"))


def _write(node, out):
    if isinstance(node, _Text):
        if node.text:
            out.append(_escape_text(node.text))
        return
    if node is None:
        return
    if node.tag in ("#document", "#document-fragment"):
        for child in node.children:
            _write(child, out)
        return
    out.append("<")
    out.append(node.tag)
    for key, value in node.attrib.items():
        out.append(' %s="%s"' % (key, _escape_attr(str(value))))
    out.append(">")
    if node.tag in _VOID_TAGS:
        return
    if node.text:
        out.append(_escape_text(node.text))
    for child in node.children:
        _write(child, out)
    out.append("</")
    out.append(node.tag)
    out.append(">")


def tostring(element_or_tree, encoding="unicode", method="html", with_tail=True, **kwargs):
    if isinstance(element_or_tree, _ElementTree):
        target = element_or_tree._doc
    else:
        target = element_or_tree
    out = []
    _write(target, out)
    text = "".join(out)
    if with_tail and getattr(target, "tail", None):
        text += target.tail
    if encoding in (None, "unicode"):
        return text
    return text.encode(encoding, "xmlcharrefreplace")


def strip_tags(html, **kwargs):
    """移除标签，保留文本（等价于 lxml.html.fromstring(html).text_content() 的简化版）。"""
    root = HTML(html)
    return root.text_content()


# ---------------------------------------------------------------------------
# XPath 词法 / 语法
# ---------------------------------------------------------------------------

_TOKEN_RE = _re.compile(r"""
      (?P<ws>\s+)
    | (?P<str>"[^"]*"|'[^']*')
    | (?P<num>\d+(?:\.\d+)?)
    | (?P<op>//|\.\.|!=|<=|>=|::|\$|[\[\]()./@|=,<>*])
    | (?P<name>[A-Za-z_][\w-]*)
""", _re.X)

_FUNCTIONS = frozenset((
    "contains", "starts-with", "ends-with", "string", "concat", "normalize-space",
    "substring", "substring-before", "substring-after", "string-length", "translate",
    "position", "last", "count", "name", "local-name", "not", "boolean", "number",
    "round", "floor", "ceiling", "sum", "true", "false", "lower-case", "upper-case",
    "text", "node",
))

_NODE_TESTS = frozenset(("text", "node", "comment"))


def _tokenize(expr):
    tokens = []
    pos = 0
    length = len(expr)
    while pos < length:
        match = _TOKEN_RE.match(expr, pos)
        if not match:
            raise XPathError("unexpected character %r at %d" % (expr[pos], pos))
        pos = match.end()
        kind = match.lastgroup
        if kind == "ws":
            continue
        tokens.append((kind, match.group(kind)))
    return tokens


class _Parser(object):
    def __init__(self, tokens):
        self.tokens = tokens
        self.pos = 0

    def peek(self, offset=0):
        idx = self.pos + offset
        if idx < len(self.tokens):
            return self.tokens[idx]
        return None

    def at(self, value):
        token = self.peek()
        return token is not None and token[1] == value

    def accept(self, value):
        if self.at(value):
            self.pos += 1
            return True
        return False

    def expect(self, value):
        if not self.accept(value):
            token = self.peek()
            raise XPathError("expected %r but got %r" % (value, token[1] if token else "end"))

    def parse(self):
        node = self.parse_or()
        if self.pos < len(self.tokens):
            raise XPathError("unexpected token %r" % (self.tokens[self.pos][1],))
        return node

    def parse_or(self):
        node = self.parse_and()
        while self.at("or"):
            self.pos += 1
            node = ("or", node, self.parse_and())
        return node

    def parse_and(self):
        node = self.parse_equality()
        while self.at("and"):
            self.pos += 1
            node = ("and", node, self.parse_equality())
        return node

    def parse_equality(self):
        node = self.parse_relational()
        while self.at("=") or self.at("!="):
            op = self.tokens[self.pos][1]
            self.pos += 1
            node = ("cmp", op, node, self.parse_relational())
        return node

    def parse_relational(self):
        node = self.parse_union()
        while self.at("<") or self.at(">") or self.at("<=") or self.at(">="):
            op = self.tokens[self.pos][1]
            self.pos += 1
            node = ("cmp", op, node, self.parse_union())
        return node

    def parse_union(self):
        node = self.parse_primary()
        if not self.at("|"):
            return node
        parts = [node]
        while self.accept("|"):
            parts.append(self.parse_primary())
        return ("union", parts)

    def parse_primary(self):
        token = self.peek()
        if token is None:
            raise XPathError("unexpected end of expression")
        kind, value = token

        if kind == "op" and value == "(":
            self.pos += 1
            node = self.parse_or()
            self.expect(")")
            preds = self.parse_predicates()
            if preds:
                node = ("filter", node, preds)
            return node

        if kind == "str":
            self.pos += 1
            return ("str", value[1:-1])

        if kind == "num":
            self.pos += 1
            return ("num", float(value))

        if kind == "op" and value == "$":
            self.pos += 1
            nxt = self.peek()
            if nxt is None or nxt[0] != "name":
                raise XPathError("$ must be followed by a variable name")
            self.pos += 1
            return ("var", nxt[1])

        if kind == "name" and self.peek(1) == ("op", "(") and value not in _NODE_TESTS:
            if value not in _FUNCTIONS:
                raise XPathError("unsupported function: %s()" % value)
            self.pos += 2
            args = []
            if not self.at(")"):
                while True:
                    args.append(self.parse_or())
                    if self.accept(","):
                        continue
                    break
            self.expect(")")
            node = ("func", value, args)
            preds = self.parse_predicates()
            if preds:
                node = ("filter", node, preds)
            return node

        return self.parse_path()

    def parse_path(self):
        absolute = False
        steps = []
        if self.at("/"):
            self.pos += 1
            absolute = True
            steps.append(self.parse_step("child"))
        elif self.at("//"):
            self.pos += 1
            absolute = True
            step = self.parse_step("desc")
            steps.extend(step)
        else:
            steps.extend(self.parse_step("child"))

        while True:
            if self.at("/"):
                self.pos += 1
                steps.extend(self.parse_step("child"))
            elif self.at("//"):
                self.pos += 1
                steps.extend(self.parse_step("desc"))
            else:
                break
        return ("path", absolute, steps)

    def parse_step(self, default_axis):
        token = self.peek()
        if token is None:
            raise XPathError("unexpected end of path")
        kind, value = token

        if kind == "op" and value == ".":
            self.pos += 1
            return [("self", "*", self.parse_predicates())]

        if kind == "op" and value == "..":
            self.pos += 1
            return [("parent", None, [])]

        axis = default_axis
        if kind == "name" and self.peek(1) == ("op", "::"):
            axis = value
            self.pos += 2
            token = self.peek()
            if token is None:
                raise XPathError("unexpected end after %s::" % axis)
            kind, value = token

        # 属性轴：@attr
        if kind == "op" and value == "@":
            self.pos += 1
            nxt = self.peek()
            if nxt is None or nxt[0] != "name":
                raise XPathError("@ must be followed by an attribute name")
            self.pos += 1
            attr_step = ("attr", nxt[1], self.parse_predicates())
            if axis == "desc":
                return [("desc", "*", []), attr_step]
            return [attr_step]

        # 节点测试
        if kind == "op" and value == "*":
            self.pos += 1
            test = "*"
        elif kind == "name":
            if value in _NODE_TESTS and self.peek(1) == ("op", "(") and self.peek(2) == ("op", ")"):
                self.pos += 3
                if value == "text":
                    test = "text"
                elif value == "comment":
                    test = "comment"
                else:
                    test = "*"
                    if axis == "child":
                        axis = "desc"
            else:
                self.pos += 1
                test = value
        else:
            raise XPathError("unexpected token %r in path" % (value,))

        return [(axis, test, self.parse_predicates())]

    def parse_predicates(self):
        preds = []
        while self.at("["):
            self.pos += 1
            preds.append(self.parse_or())
            self.expect("]")
        return preds


_PARSE_CACHE = {}


def _parse_xpath(expr):
    text = str(expr).strip()
    if not text:
        raise XPathError("empty xpath")
    cached = _PARSE_CACHE.get(text)
    if cached is not None:
        return cached
    tree = _Parser(_tokenize(text)).parse()
    if len(_PARSE_CACHE) > 512:
        _PARSE_CACHE.clear()
    _PARSE_CACHE[text] = tree
    return tree


# ---------------------------------------------------------------------------
# XPath 求值
# ---------------------------------------------------------------------------

class _Ctx(object):
    __slots__ = ("node", "position", "size", "doc", "variables")

    def __init__(self, node, position, size, doc, variables):
        self.node = node
        self.position = position
        self.size = size
        self.doc = doc
        self.variables = variables


def _string_value(node):
    if isinstance(node, _Text):
        return node.text or ""
    if isinstance(node, _Attr):
        return node.value
    if isinstance(node, Element):
        return "".join(node.itertext())
    return str(node)


def _to_str(value):
    if isinstance(value, list):
        return _to_str(value[0]) if value else ""
    if isinstance(value, _Text):
        return value.text or ""
    if isinstance(value, _Attr):
        return value.value
    if isinstance(value, Element):
        return "".join(value.itertext())
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, float):
        if value == int(value):
            return str(int(value))
        return repr(value)
    if value is None:
        return ""
    return str(value)


_NAN = float("nan")


def _to_num(value):
    if isinstance(value, list):
        return _to_num(value[0]) if value else _NAN
    if isinstance(value, bool):
        return 1.0 if value else 0.0
    if isinstance(value, (int, float)):
        return float(value)
    text = _to_str(value).strip()
    try:
        return float(text)
    except (TypeError, ValueError):
        return _NAN


def _to_bool(value):
    if isinstance(value, list):
        return len(value) > 0
    if isinstance(value, bool):
        return value
    if isinstance(value, (int, float)):
        return not (value == 0 or value != value)
    if isinstance(value, str):
        return len(value) > 0
    if value is None:
        return False
    return bool(value)


def _convert_result(result):
    if isinstance(result, list):
        out = []
        for item in result:
            if isinstance(item, _Text):
                out.append(item.text or "")
            elif isinstance(item, _Attr):
                out.append(item.value)
            else:
                out.append(item)
        return out
    return result


def _matches(el, test):
    if not isinstance(el, Element):
        return False
    if test is None or test == "*" or test == "node":
        return True
    return el.tag == test


def _direct_texts(el):
    out = []
    if el.text:
        out.append(_Text(el.text, el))
    for child in el.children:
        if child.tail:
            out.append(_Text(child.tail, el))
    return out


def _subtree_texts(el, out):
    if el.text:
        out.append(_Text(el.text, el))
    for child in el.children:
        _subtree_texts(child, out)
        if child.tail:
            out.append(_Text(child.tail, el))


def _descendant_elements(node, include_self=False):
    out = []

    def walk(el):
        for child in el.children:
            out.append(child)
            walk(child)

    if include_self and isinstance(node, Element):
        out.append(node)
    walk(node)
    return out


def _apply_step(node, axis, test):
    if isinstance(node, _Text):
        if axis == "self":
            return [node] if test in ("*", "text", "node") else []
        if axis == "parent":
            return [node.parent] if node.parent is not None else []
        return []

    if not isinstance(node, Element):
        return []

    if axis == "self":
        return [node] if _matches(node, test) else []

    if axis == "parent":
        parent = node.parent
        if parent is None:
            return []
        return [parent] if _matches(parent, test) or test in (None, "*") else []

    if axis == "attr" or axis == "attribute":
        if test in node.attrib:
            return [_Attr(node.attrib[test], node, test)]
        return []

    if axis == "child":
        if test == "text":
            return _direct_texts(node)
        if test == "comment":
            return []
        if test in ("*", "node"):
            return list(node.children)
        return [child for child in node.children if child.tag == test]

    if axis == "desc" or axis == "descendant":
        return _apply_descendant(node, test, include_self=(axis == "descendant-or-self"))

    if axis == "descendant-or-self":
        return _apply_descendant(node, test, include_self=True)

    if axis == "ancestor" or axis == "ancestor-or-self":
        out = []
        current = node if axis == "ancestor-or-self" else node.parent
        while current is not None:
            if _matches(current, test):
                out.append(current)
            current = current.parent
        return out

    if axis == "following-sibling" or axis == "preceding-sibling":
        parent = node.parent
        if parent is None:
            return []
        siblings = parent.children
        try:
            idx = siblings.index(node)
        except ValueError:
            return []
        if axis == "following-sibling":
            candidates = siblings[idx + 1:]
        else:
            candidates = siblings[:idx]
        return [s for s in candidates if _matches(s, test)]

    raise XPathError("unsupported axis: %s" % axis)


def _apply_descendant(node, test, include_self=False):
    if test == "text":
        out = []
        _subtree_texts(node, out)
        return out
    if test == "attribute":
        out = []
        for el in _descendant_elements(node, include_self=True):
            for name, value in el.attrib.items():
                out.append(_Attr(value, el, name))
        return out
    if test == "comment":
        return []
    elements = _descendant_elements(node, include_self=include_self)
    if test in ("*", "node"):
        return elements
    return [el for el in elements if el.tag == test]


def _node_key(item):
    """并集 `|` 去重用的节点标识（按节点身份，而不是文本内容）。"""
    if isinstance(item, _Text):
        return ("text", id(item.parent), item.text)
    if isinstance(item, _Attr):
        return ("attr", id(item.owner), item.name)
    if isinstance(item, Element):
        return ("el", id(item))
    if isinstance(item, str):
        return ("str", item)
    return ("val", id(item))


def _unique_nodes(items):
    out = []
    seen = set()
    for item in items:
        if isinstance(item, str):
            out.append(item)
            continue
        key = id(item)
        if key in seen:
            continue
        seen.add(key)
        out.append(item)
    return out


def _apply_predicates(items, preds, ctx):
    current = items
    for pred in preds:
        if not current:
            break
        kept = []
        total = len(current)
        for idx, item in enumerate(current):
            sub_ctx = _Ctx(item, idx + 1, total, ctx.doc, ctx.variables)
            value = _evaluate(pred, sub_ctx)
            if isinstance(value, float):
                if not (value != value) and int(value) == idx + 1:
                    kept.append(item)
            elif _to_bool(value):
                kept.append(item)
        current = kept
    return current


def _eval_path(node, ctx):
    _, absolute, steps = node
    current = [ctx.doc] if absolute else [ctx.node]
    for axis, test, preds in steps:
        nxt = []
        for item in current:
            values = _apply_step(item, axis, test)
            if values:
                nxt.extend(values)
        nxt = _unique_nodes(nxt)
        if preds:
            nxt = _apply_predicates(nxt, preds, ctx)
        current = nxt
        if not current:
            break
    return current


def _compare_scalar(op, left, right):
    if isinstance(left, bool) or isinstance(right, bool):
        left = _to_num(left)
        right = _to_num(right)
    if isinstance(left, (int, float)) or isinstance(right, (int, float)):
        a = _to_num(left)
        b = _to_num(right)
        if (a != a) or (b != b):
            return op == "!="
        if op == "=":
            return a == b
        if op == "!=":
            return a != b
        if op == "<":
            return a < b
        if op == ">":
            return a > b
        if op == "<=":
            return a <= b
        if op == ">=":
            return a >= b
        return False
    a = _to_str(left)
    b = _to_str(right)
    if op == "=":
        return a == b
    if op == "!=":
        return a != b
    if op == "<":
        return a < b
    if op == ">":
        return a > b
    if op == "<=":
        return a <= b
    if op == ">=":
        return a >= b
    return False


def _compare(op, left, right):
    if isinstance(left, list) or isinstance(right, list):
        left_items = left if isinstance(left, list) else [left]
        right_items = right if isinstance(right, list) else [right]
        for x in left_items:
            for y in right_items:
                if _compare_scalar(op, x, y):
                    return True
        return False
    return _compare_scalar(op, left, right)


def _call_function(name, arg_nodes, ctx):
    args = [_evaluate(arg, ctx) for arg in arg_nodes]

    if name == "contains":
        return _to_str(args[0]) .find(_to_str(args[1])) >= 0 if len(args) >= 2 else False
    if name == "starts-with":
        return _to_str(args[0]).startswith(_to_str(args[1])) if len(args) >= 2 else False
    if name == "ends-with":
        return _to_str(args[0]).endswith(_to_str(args[1])) if len(args) >= 2 else False
    if name == "string":
        return _to_str(args[0] if args else ctx.node)
    if name == "concat":
        return "".join(_to_str(value) for value in args)
    if name == "normalize-space":
        return " ".join(_to_str(args[0] if args else ctx.node).split())
    if name == "string-length":
        return float(len(_to_str(args[0] if args else ctx.node)))
    if name == "substring":
        text = _to_str(args[0]) if args else ""
        if len(args) < 2:
            return text
        start = _to_num(args[1])
        if start != start:
            return ""
        start = int(round(start))
        begin = max(start - 1, 0)
        if len(args) >= 3:
            length = _to_num(args[2])
            if length != length:
                return ""
            end = max(int(round(start + length)) - 1, 0)
            return text[begin:end]
        return text[begin:]
    if name == "substring-before":
        text, marker = (_to_str(args[0]), _to_str(args[1])) if len(args) >= 2 else ("", "")
        idx = text.find(marker)
        return text[:idx] if idx >= 0 else ""
    if name == "substring-after":
        text, marker = (_to_str(args[0]), _to_str(args[1])) if len(args) >= 2 else ("", "")
        idx = text.find(marker)
        return text[idx + len(marker):] if idx >= 0 else ""
    if name == "translate":
        if len(args) < 3:
            return _to_str(args[0]) if args else ""
        text, src, dst = _to_str(args[0]), _to_str(args[1]), _to_str(args[2])
        table = {}
        for idx, ch in enumerate(src):
            if ch not in table:
                table[ch] = dst[idx] if idx < len(dst) else ""
        return "".join(table.get(ch, ch) for ch in text)
    if name == "lower-case":
        return _to_str(args[0] if args else ctx.node).lower()
    if name == "upper-case":
        return _to_str(args[0] if args else ctx.node).upper()
    if name == "not":
        return not _to_bool(args[0] if args else [])
    if name == "boolean":
        return _to_bool(args[0] if args else [])
    if name == "number":
        return _to_num(args[0] if args else ctx.node)
    if name == "round":
        value = _to_num(args[0] if args else ctx.node)
        return float(int(value + 0.5)) if value == value else value
    if name == "floor":
        value = _to_num(args[0] if args else ctx.node)
        return float(int(value // 1)) if value == value else value
    if name == "ceiling":
        value = _to_num(args[0] if args else ctx.node)
        return float(-int(-value // 1)) if value == value else value
    if name == "sum":
        values = args[0] if args and isinstance(args[0], list) else []
        return float(sum(_to_num(v) for v in values))
    if name == "position":
        return float(ctx.position)
    if name == "last":
        return float(ctx.size)
    if name == "count":
        value = args[0] if args else []
        if isinstance(value, list):
            return float(len(value))
        return 1.0
    if name == "name" or name == "local-name":
        target = args[0] if args else [ctx.node]
        if isinstance(target, list):
            target = target[0] if target else None
        if isinstance(target, Element):
            tag = target.tag
            return tag.split(":", 1)[1] if ":" in tag else tag
        return ""
    if name == "true":
        return True
    if name == "false":
        return False
    if name == "text":
        if isinstance(ctx.node, Element):
            return _direct_texts(ctx.node)
        if isinstance(ctx.node, _Text):
            return [ctx.node]
        return []
    if name == "node":
        return [ctx.node]

    raise XPathError("unsupported function: %s()" % name)


def _evaluate(node, ctx):
    kind = node[0]
    if kind == "path":
        return _eval_path(node, ctx)
    if kind == "str":
        return node[1]
    if kind == "num":
        return node[1]
    if kind == "var":
        value = ctx.variables.get(node[1], "")
        if isinstance(value, float):
            return value
        if isinstance(value, bool):
            return value
        return _to_str(value)
    if kind == "or":
        return _to_bool(_evaluate(node[1], ctx)) or _to_bool(_evaluate(node[2], ctx))
    if kind == "and":
        return _to_bool(_evaluate(node[1], ctx)) and _to_bool(_evaluate(node[2], ctx))
    if kind == "cmp":
        return _compare(node[1], _evaluate(node[2], ctx), _evaluate(node[3], ctx))
    if kind == "func":
        return _call_function(node[1], node[2], ctx)
    if kind == "filter":
        base = _evaluate(node[1], ctx)
        items = base if isinstance(base, list) else [base]
        return _apply_predicates(items, node[2], ctx)
    if kind == "union":
        out = []
        seen = set()
        for part in node[1]:
            value = _evaluate(part, ctx)
            items = value if isinstance(value, list) else [value]
            for item in items:
                key = _node_key(item)
                if key in seen:
                    continue
                seen.add(key)
                out.append(item)
        return out
    raise XPathError("unknown expression node: %s" % (kind,))
