# Copyright Nige Ltd. Author: Nigel Hamilton.
from html import escape


def run(text):
    return escape(text, quote=True).replace("&#x27;", "&#39;")
