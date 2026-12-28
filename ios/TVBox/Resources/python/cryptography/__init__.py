# -*- coding: utf-8 -*-
"""cryptography 包的最小兼容子集：仅有 hazmat.primitives.ciphers 的 Cipher / algorithms / modes，
以及一个空的 hashes 与 default_backend，用于运行依赖 AES-CBC / AES-CTR 的电视盒子蜘蛛。"""
__version__ = "42.0.0+tvbox"
