# -*- coding: utf-8 -*-
"""cryptography 的 algorithms 模块：只实现 AES。"""


class AES(object):
    name = "AES"
    block_size = 128
    key_sizes = frozenset([128, 192, 256])

    def __init__(self, key):
        if isinstance(key, str):
            key = key.encode("utf-8")
        self.key = bytes(key)
        if len(self.key) not in (16, 24, 32):
            raise ValueError("Invalid key size (%d) for AES." % (len(self.key) * 8))
