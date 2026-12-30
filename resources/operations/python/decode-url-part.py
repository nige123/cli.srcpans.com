# Copyright Nige Ltd. Author: Nigel Hamilton.
from urllib.parse import unquote


def run(text):
    return unquote(text, errors="strict")
