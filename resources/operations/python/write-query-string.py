# Copyright Nige Ltd. Author: Nigel Hamilton.
from urllib.parse import quote, urlencode


def run(pairs):
    return urlencode([tuple(pair) for pair in pairs], quote_via=quote, safe="")
