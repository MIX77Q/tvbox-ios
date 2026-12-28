# -*- coding: utf-8 -*-
"""Crypto.PublicKey.RSA 的最小兼容实现：解析 DER/PEM 公钥并做原始/RSAES-PKCS1-v1_5 加密。"""
import base64
import os

from Crypto.Cipher import PKCS1_v1_5  # noqa: F401  (re-export)


def _read_asn1(data, pos):
    tag = data[pos]
    pos += 1
    length = data[pos]
    pos += 1
    if length & 0x80:
        n = length & 0x7f
        length = int.from_bytes(data[pos:pos + n], "big")
        pos += n
    return tag, data[pos:pos + length], pos + length


def _parse_der_ints(seq):
    pos = 0
    out = []
    while pos < len(seq):
        tag, value, pos = _read_asn1(seq, pos)
        if tag == 0x02:
            out.append(int.from_bytes(value, "big"))
        elif tag == 0x30:
            # BIT STRING 内层或嵌套序列
            continue
    return out


class RsaKey(object):
    def __init__(self, n, e, d=None):
        self.n = n
        self.e = e
        self.d = d

    def size_in_bits(self):
        return self.n.bit_length()

    def sizeInBytes(self):
        return (self.n.bit_length() + 7) // 8

    def has_private(self):
        return self.d is not None

    def encrypt(self, plaintext, padding=None):
        k = self.sizeInBytes()
        plaintext = bytes(plaintext)
        if len(plaintext) > k - 11:
            raise ValueError("Plaintext too large")
        if padding is None:
            ps = b""
            for _ in range(k - len(plaintext) - 3):
                b = 0
                while b == 0:
                    b = os.urandom(1)[0]
                ps += bytes([b])
            em = b"\x00\x02" + ps + b"\x00" + plaintext
        else:
            em = bytes(padding(plaintext))
        m = int.from_bytes(em, "big")
        return pow(m, self.e, self.n).to_bytes(k, "big")

    def export_key(self, format="PEM"):
        return self.publickey().export_key(format)


def import_key(extern_key, passphrase=None):
    if isinstance(extern_key, str):
        text = extern_key.strip()
        if text.startswith("-----BEGIN"):
            body = "".join(line for line in text.splitlines() if not line.startswith("-----"))
            data = base64.b64decode(body)
        else:
            data = base64.b64decode(text)
    else:
        data = bytes(extern_key)
    tag, seq, _ = _read_asn1(data, 0)
    if tag != 0x30:
        raise ValueError("Invalid RSA key")
    # SubjectPublicKeyInfo: SEQUENCE { AlgorithmIdentifier, BIT STRING }
    pos = 0
    t1, _alg, pos = _read_asn1(seq, pos)
    t2, bits, pos = _read_asn1(seq, pos)
    if t1 == 0x30 and t2 == 0x03:
        inner = bits[1:]  # 去掉未使用位数
        t3, rsa_seq, _ = _read_asn1(inner, 0)
        nums = _parse_der_ints(rsa_seq)
    else:
        nums = _parse_der_ints(seq)
    if len(nums) < 2:
        raise ValueError("Invalid RSA key")
    return RsaKey(nums[0], nums[1], nums[2] if len(nums) > 2 else None)


importKey = import_key
