# Copyright Nige Ltd. Author: Nigel Hamilton.
from urllib.parse import parse_qsl


def run(text):
    return [list(pair) for pair in parse_qsl(text, keep_blank_values=True)]
