# Copyright Nige Ltd. Author: Nigel Hamilton.
import re


def run(text):
    return bool(re.fullmatch(r"[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}", text))
