# Copyright Nige Ltd. Author: Nigel Hamilton.
import re


def covered(found):
    return re.sub(r"\d(?=(?:\D*\d){4})", "*", found[0])


def run(text):
    return re.sub(r"\b\d(?:[ -]?\d){12,18}\b", covered, text)
