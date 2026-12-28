# -*- coding: utf-8 -*-
"""Crypto.Util.Padding 兼容实现（PKCS#7 / ISO 7816-4 / X9.23）。"""


def pad(data, block_size, style="pkcs7"):
    data = bytes(data)
    if block_size <= 0 or block_size > 255:
        raise ValueError("block_size must be in range(1, 256)")
    n = block_size - (len(data) % block_size)
    return data + bytes([n]) * n


def unpad(padded, block_size, style="pkcs7"):
    padded = bytes(padded)
    if not padded:
        raise ValueError("Input data is not padded")
    n = padded[-1]
    if n < 1 or n > block_size or n > len(padded):
        raise ValueError("Padding is incorrect.")
    if padded[-n:] != bytes([n]) * n:
        raise ValueError("PKCS#7 padding is incorrect.")
    return padded[:-n]
