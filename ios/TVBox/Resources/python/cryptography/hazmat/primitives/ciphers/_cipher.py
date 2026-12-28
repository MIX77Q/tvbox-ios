# -*- coding: utf-8 -*-
from _tvbox_aes import AES as _Core

from . import algorithms, modes


class _Ctx(object):
    """encryptor() / decryptor() 返回的上下文；update() 可多次调用，finalize() 收尾。"""

    def __init__(self, cipher, encrypting):
        self._cipher = cipher
        self._encrypting = encrypting
        self._buf = b""
        self._core = _Core(cipher._alg.key)
        self._mode = cipher.mode

    def update(self, data):
        data = bytes(data)
        if isinstance(self._mode, modes.CTR):
            return self._core.ctr(data, b"", self._mode.nonce)
        self._buf += data
        if isinstance(self._mode, modes.ECB):
            if not self._encrypting and len(self._buf) % 16:
                cut = len(self._buf) - (len(self._buf) % 16)
            elif self._encrypting and len(self._buf) % 16:
                return b""
            else:
                cut = len(self._buf)
        else:
            cut = len(self._buf) - (len(self._buf) % 16)
        if cut <= 0:
            return b""
        chunk, self._buf = self._buf[:cut], self._buf[cut:]
        return self._run(chunk)

    def _run(self, chunk):
        if isinstance(self._mode, modes.ECB):
            return self._core.encrypt_ecb(chunk) if self._encrypting else self._core.decrypt_ecb(chunk)
        if isinstance(self._mode, modes.CBC):
            return self._core.encrypt_cbc(chunk, self._mode.iv) if self._encrypting else self._core.decrypt_cbc(chunk, self._mode.iv)
        raise NotImplementedError("mode %s not supported by shim" % type(self._mode).__name__)

    def finalize(self):
        # 真实 cryptography 会对不完整块抛错；这里宽松处理：加密时补 PKCS7，解密时丢弃残余
        if not self._buf:
            return b""
        buf, self._buf = self._buf, b""
        if self._encrypting:
            if len(buf) % 16:
                n = 16 - len(buf) % 16
                buf += bytes([n]) * n
            return self._run(buf)
        if len(buf) % 16 == 0:
            return self._run(buf)
        return b""


class Cipher(object):
    def __init__(self, algorithm, mode, backend=None):
        if not isinstance(algorithm, algorithms.AES):
            raise NotImplementedError("only AES is supported by tvbox shim")
        if mode is None:
            raise ValueError("mode must be specified")
        self._alg = algorithm
        self.mode = mode

    def encryptor(self):
        return _Ctx(self, True)

    def decryptor(self):
        return _Ctx(self, False)
