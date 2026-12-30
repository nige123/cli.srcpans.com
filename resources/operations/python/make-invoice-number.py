# Copyright Nige Ltd. Author: Nigel Hamilton.
import re


def run(last):
    found = re.fullmatch(r"(.*?)(\d+)", last)
    if not found:
        raise ValueError("NO_NUMBER: there is no number at the end")
    return found[1] + str(int(found[2]) + 1).zfill(len(found[2]))
