# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(bytes):
    import re
    import uuid
    if not re.fullmatch(r"[0-9a-fA-F]{32}", bytes):
        raise ValueError("INVALID_BYTES: give 16 bytes, as 32 hex digits")
    return str(uuid.UUID(hex=bytes, version=4))
