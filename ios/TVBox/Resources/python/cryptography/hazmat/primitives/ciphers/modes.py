# -*- coding: utf-8 -*-
"""cryptography 的 modes 模块：CBC / CTR / ECB / CFB / OFB。"""


class CBC(object):
    name = "CBC"

    def __init__(self, iv):
        self.iv = bytes(iv) if isinstance(iv, (bytes, bytearray)) else iv
        if len(self.iv) != 16:
            raise ValueError("Invalid IV length (%d) for CBC" % len(self.iv))


class CTR(object):
    name = "CTR"

    def __init__(self, nonce):
        # cryptography 的 CTR 参数是一个大端整数计数器
        if not isinstance(nonce, int):
            raise TypeError("CTR nonce must be an integer")
        self.nonce = nonce


class ECB(object):
    name = "ECB"


class CFB(object):
    name = "CFB"

    def __init__(self, iv):
        self.iv = bytes(iv)


class OFB(object):
    name = "OFB"

    def __init__(self, iv):
        self.iv = bytes(iv)
