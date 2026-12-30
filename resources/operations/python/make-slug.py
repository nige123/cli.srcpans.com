# Copyright Nige Ltd. Author: Nigel Hamilton.
import re
import unicodedata


def run(title):
    plain = "".join(letter for letter in unicodedata.normalize("NFD", title) if not unicodedata.combining(letter))
    return "-".join(re.findall(r"[a-z0-9]+", plain.lower()))
