# -*- coding: utf-8 -*-
"""lxml 兼容包（仅提供 etree）。

实现见 lxml/etree.py：纯 Python 的 HTML 解析器 + XPath 子集，用于运行依赖
`from lxml import etree` 的电视盒子 Python 蜘蛛。
"""

from . import etree  # noqa: F401

__all__ = ["etree"]
