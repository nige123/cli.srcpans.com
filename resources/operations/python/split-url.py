# Copyright Nige Ltd. Author: Nigel Hamilton.
from urllib.parse import urlsplit


def run(address):
    parts = urlsplit(address)
    if not parts.scheme or not parts.hostname:
        raise ValueError("INVALID_ADDRESS: that is not a web address")
    return {"scheme": parts.scheme, "host": parts.hostname, "port": str(parts.port or ""),
            "path": parts.path, "query": parts.query, "fragment": parts.fragment}
