# Copyright Nige Ltd. Author: Nigel Hamilton.
import re


def run(digits):
    if not re.fullmatch(r"[0-9]{12}", digits):
        raise ValueError("INVALID_DIGITS: a barcode has twelve digits before its last")
    total = sum(int(digit) * (3 if place % 2 else 1) for place, digit in enumerate(digits))
    return str(-total % 10)
