# Copyright Nige Ltd. Author: Nigel Hamilton.
import re


def run(text):
    found = re.fullmatch(r"([A-Z]{1,2}[0-9][A-Z0-9]?)([0-9][A-Z]{2})", "".join(text.upper().split()))
    if not found:
        raise ValueError("INVALID_POSTCODE: that is not the shape of a postcode")
    return f"{found[1]} {found[2]}"
