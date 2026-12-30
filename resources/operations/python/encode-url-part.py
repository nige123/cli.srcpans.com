# Copyright Nige Ltd. Author: Nigel Hamilton.
from urllib.parse import quote


def run(text):
    return quote(text, safe="")
