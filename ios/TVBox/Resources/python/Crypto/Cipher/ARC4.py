# -*- coding: utf-8 -*-
from _tvbox_aes import rc4


class _ARC4(object):
    def __init__(self, key):
        self._key = bytes(key)

    def encrypt(self, data):
        return rc4(self._key, bytes(data))

    def decrypt(self, data):
        return rc4(self._key, bytes(data))


def new(key, *args, **kwargs):
    if isinstance(key, str):
        key = key.encode("utf-8")
    return _ARC4(key)
