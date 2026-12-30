# Copyright Nige Ltd. Author: Nigel Hamilton.
import hashlib
import hmac
import struct


def run(secret, time):
    digest = hmac.new(secret.encode(), struct.pack(">Q", time // 30), hashlib.sha1).digest()
    start = digest[-1] & 15
    number = struct.unpack(">I", digest[start:start + 4])[0] & 0x7FFFFFFF
    return f"{number % 1_000_000:06d}"
