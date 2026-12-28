# -*- coding: utf-8 -*-
"""pyquery 的轻量兼容实现（基于已内置的 bs4）。

覆盖蜘蛛常用写法：
    d = pq(html)
    d('a').items() / d('h1').text() / d('.x').attr('href') / d('h1').eq(0)
    item.find('.dytit') / j('a') / len(d('a')) / bool(d('.x'))
"""

from bs4 import BeautifulSoup, Tag, NavigableString

__all__ = ["PyQuery"]


def _text_of(node):
    if isinstance(node, NavigableString):
        return str(node)
    if hasattr(node, "get_text"):
        return node.get_text()
    return str(node)


class PyQuery(object):
    def __init__(self, html=None, selector=None):
        self._nodes = []
        if html is None:
            return
        if isinstance(html, PyQuery):
            self._nodes = list(html._nodes)
        elif isinstance(html, (BeautifulSoup, Tag)):
            self._nodes = [html]
        elif isinstance(html, (list, tuple)):
            for item in html:
                if isinstance(item, PyQuery):
                    self._nodes.extend(item._nodes)
                elif isinstance(item, (BeautifulSoup, Tag)):
                    self._nodes.append(item)
                elif isinstance(item, str):
                    self._nodes.extend(PyQuery(item)._nodes)
        elif isinstance(html, bytes):
            self._nodes = PyQuery(html.decode("utf-8", "replace"))._nodes
        elif isinstance(html, str):
            text = html
            if text.strip():
                self._nodes = [BeautifulSoup(text, "html.parser")]
        if selector:
            self._nodes = self._select(selector)

    # ------------------------------------------------------------------
    def _select(self, selector):
        out = []
        for node in self._nodes:
            try:
                out.extend(node.select(selector))
            except Exception:
                continue
        return out

    def __call__(self, selector=None):
        if selector is None:
            return self
        result = PyQuery()
        result._nodes = self._select(selector)
        return result

    def find(self, selector):
        return self(selector)

    # ------------------------------------------------------------------
    @property
    def length(self):
        return len(self._nodes)

    def __len__(self):
        return len(self._nodes)

    def __bool__(self):
        return len(self._nodes) > 0

    __nonzero__ = __bool__

    def __iter__(self):
        for node in self._nodes:
            yield PyQuery(node)

    def items(self):
        for node in self._nodes:
            yield PyQuery(node)

    def __getitem__(self, index):
        if isinstance(index, slice):
            result = PyQuery()
            result._nodes = self._nodes[index]
            return result
        return self._nodes[index]

    def eq(self, index):
        result = PyQuery()
        try:
            result._nodes = [self._nodes[index]]
        except IndexError:
            result._nodes = []
        return result

    # ------------------------------------------------------------------
    def attr(self, name, value=None):
        if name is None:
            node = self._nodes[0] if self._nodes else None
            if isinstance(node, Tag):
                return dict(node.attrs)
            return {}
        if value is None:
            for node in self._nodes:
                if isinstance(node, Tag):
                    raw = node.attrs.get(name)
                    if isinstance(raw, (list, tuple)):
                        return " ".join(raw)
                    return raw
            return None
        for node in self._nodes:
            if isinstance(node, Tag):
                node.attrs[name] = value
        return self

    def text(self, value=None):
        if value is not None:
            if self._nodes and isinstance(self._nodes[0], Tag):
                self._nodes[0].clear()
                self._nodes[0].append(value)
            return self
        if not self._nodes:
            return ""
        return " ".join(_text_of(node) for node in self._nodes)

    def html(self):
        if not self._nodes:
            return None
        node = self._nodes[0]
        if isinstance(node, BeautifulSoup):
            return str(node)
        if isinstance(node, Tag):
            return node.decode_contents()
        return str(node)

    def outer_html(self):
        if not self._nodes:
            return ""
        return str(self._nodes[0])

    # ------------------------------------------------------------------
    def parent(self):
        result = PyQuery()
        for node in self._nodes:
            parent = getattr(node, "parent", None)
            if isinstance(parent, Tag):
                result._nodes.append(parent)
        return result

    def children(self, selector=None):
        result = PyQuery()
        for node in self._nodes:
            for child in getattr(node, "children", []):
                if isinstance(child, Tag):
                    result._nodes.append(child)
        return result(selector) if selector else result

    def next(self):
        result = PyQuery()
        for node in self._nodes:
            sibling = getattr(node, "find_next_sibling", None)
            if sibling:
                nxt = node.find_next_sibling()
                if isinstance(nxt, Tag):
                    result._nodes.append(nxt)
        return result

    def prev(self):
        result = PyQuery()
        for node in self._nodes:
            sibling = getattr(node, "find_previous_sibling", None)
            if sibling:
                prev = node.find_previous_sibling()
                if isinstance(prev, Tag):
                    result._nodes.append(prev)
        return result

    def remove(self):
        for node in self._nodes:
            if isinstance(node, Tag):
                node.decompose()
        self._nodes = []
        return self

    def each(self, func):
        for index, node in enumerate(self._nodes):
            wrapped = PyQuery(node)
            if func(index, wrapped) is False:
                break
        return self

    def filter(self, selector):
        result = PyQuery()
        for node in self._nodes:
            if not isinstance(node, Tag):
                continue
            try:
                if node.select(selector) and node in node.select(selector):
                    result._nodes.append(node)
                    continue
            except Exception:
                pass
            try:
                # 用 soup.select 在整棵树上筛，借助唯一属性判断
                root = node
                while getattr(root, "parent", None) is not None:
                    root = root.parent
                if node in root.select(selector):
                    result._nodes.append(node)
            except Exception:
                continue
        return result

    def __repr__(self):
        return "<PyQuery %d nodes>" % len(self._nodes)
