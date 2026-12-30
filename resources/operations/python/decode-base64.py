# Copyright Nige Ltd. Author: Nigel Hamilton.
import base64
import binascii


def run(text):
    try:
        return base64.b64decode(text, validate=True).decode()
    except (binascii.Error, UnicodeDecodeError) as problem:
        raise ValueError(f"INVALID_BASE64: {problem}")
