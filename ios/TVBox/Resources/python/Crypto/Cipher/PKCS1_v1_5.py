# -*- coding: utf-8 -*-
"""Crypto.Cipher.PKCS1_v1_5 兼容实现（加密/解密）。"""
import os


class PKCS115_Cipher(object):
    def __init__(self, key):
        self._key = key

    def can_encrypt(self):
        return True

    def can_decrypt(self):
        return getattr(self._key, "has_private", lambda: False)()

    def encrypt(self, message):
        k = self._key.sizeInBytes()
        message = bytes(message)
        if len(message) > k - 11:
            raise ValueError("Plaintext is too long.")
        ps = bytearray()
        while len(ps) < k - len(message) - 3:
            b = os.urandom(1)[0]
            if b:
                ps.append(b)
        em = b"\x00\x02" + bytes(ps) + b"\x00" + message
        m = int.from_bytes(em, "big")
        return pow(m, self._key.e, self._key.n).to_bytes(k, "big")

    def decrypt(self, ciphertext, sentinel=None):
        k = self._key.sizeInBytes()
        c = int.from_bytes(bytes(ciphertext), "big")
        if not getattr(self._key, "has_private", lambda: False)():
            raise TypeError("No private key")
        em = pow(c, self._key.d, self._key.n).to_bytes(k, "big")
        if not em.startswith(b"\x00\x02"):
            return sentinel
        idx = em.find(b"\x00", 2)
        if idx < 10:
            return sentinel
        return em[idx + 1:]


def new(key, *args, **kwargs):
    return PKCS115_Cipher(key)
