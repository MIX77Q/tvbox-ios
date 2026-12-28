# -*- coding: utf-8 -*-
"""占位实现：部分蜘蛛只 import hashes 但未实际调用。"""
import hashlib


class _Hash(object):
    def __init__(self, name):
        self.name = name
        self._h = hashlib.new(name)

    def update(self, data):
        self._h.update(data)

    def finalize(self):
        return self._h.digest()

    def copy(self):
        new = _Hash(self.name)
        new._h = self._h.copy()
        return new


class MD5(_Hash):
    name = "md5"

    def __init__(self): super().__init__("md5")


class SHA1(_Hash):
    name = "sha1"

    def __init__(self): super().__init__("sha1")


class SHA256(_Hash):
    name = "sha256"

    def __init__(self): super().__init__("sha256")


class SHA512(_Hash):
    name = "sha512"

    def __init__(self): super().__init__("sha512")
