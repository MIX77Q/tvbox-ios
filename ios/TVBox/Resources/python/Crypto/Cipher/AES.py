# -*- coding: utf-8 -*-
"""Crypto.Cipher.AES 的最小兼容实现（ECB / CBC / CTR）。"""
from _tvbox_aes import AES as _Core

MODE_ECB = 1
MODE_CBC = 2
MODE_CFB = 3
MODE_OFB = 5
MODE_CTR = 6
MODE_GCM = 11
MODE_CCM = 8
MODE_EAX = 9
MODE_SIV = 10
MODE_OPENPGP = 12


def _pkcs7_pad(data, block_size=16):
    n = block_size - (len(data) % block_size)
    return data + bytes([n]) * n


class _Cipher(object):
    def __init__(self, key, mode, iv=None, nonce=b"", initial_value=0, **kwargs):
        self._core = _Core(bytes(key))
        self.mode = mode
        self.block_size = 16
        self.iv = bytes(iv) if isinstance(iv, (bytes, bytearray)) else iv
        self._nonce = bytes(nonce or b"")
        self._initial_value = initial_value
        if mode in (MODE_CBC,) and (not isinstance(self.iv, (bytes, bytearray)) or len(self.iv) != 16):
            raise ValueError("CBC mode requires a 16-byte IV")
        if mode == MODE_CTR and initial_value in (None, 0) and kwargs.get("counter") is not None:
            self._initial_value = 0

    # --- 加解密 ---
    def encrypt(self, data):
        data = bytes(data)
        if self.mode == MODE_ECB:
            if len(data) % 16:
                data = _pkcs7_pad(data)
            return self._core.encrypt_ecb(data)
        if self.mode == MODE_CBC:
            if len(data) % 16:
                data = _pkcs7_pad(data)
            return self._core.encrypt_cbc(data, self.iv)
        if self.mode == MODE_CTR:
            return self._core.ctr(data, self._nonce, self._initial_value)
        raise NotImplementedError("AES mode %s not supported by shim" % (self.mode,))

    def decrypt(self, data):
        data = bytes(data)
        if self.mode == MODE_ECB:
            if len(data) % 16:
                data = data[: len(data) - len(data) % 16]
            return self._core.decrypt_ecb(data)
        if self.mode == MODE_CBC:
            if len(data) % 16:
                data = data[: len(data) - len(data) % 16]
            return self._core.decrypt_cbc(data, self.iv)
        if self.mode == MODE_CTR:
            return self._core.ctr(data, self._nonce, self._initial_value)
        raise NotImplementedError("AES mode %s not supported by shim" % (self.mode,))

    # GCM/EAX 等认证模式：蜘蛛只用到较少场景，这里给出明确错误
    def digest(self):
        raise NotImplementedError("AEAD digest not supported by shim")

    def verify(self, mac_tag):
        raise NotImplementedError("AEAD verify not supported by shim")

    def update(self, chunk):
        return self.encrypt(chunk)


def new(key, mode, *args, **kwargs):
    iv = kwargs.get("iv") or kwargs.get("IV")
    if mode == MODE_CBC and iv is None and args:
        iv = args[0]
    if isinstance(key, str):
        key = key.encode("utf-8")
    return _Cipher(key, mode, iv=iv, nonce=kwargs.get("nonce", b""),
                   initial_value=kwargs.get("initial_value", 0), counter=kwargs.get("counter"))
