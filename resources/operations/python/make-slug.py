# Copyright Nige Ltd. Author: Nigel Hamilton.
import re
import unicodedata


def run(title):
    # NFD splits é into e and its accent, so the accent can go and the e stay.
    letters = unicodedata.normalize("NFD", title)
    plain = "".join(letter for letter in letters if not is_mark(letter))
    return "-".join(re.findall(r"[a-z0-9]+", plain.lower()))


def is_mark(letter):
    return unicodedata.category(letter).startswith("M")
