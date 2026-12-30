# Copyright Nige Ltd. Author: Nigel Hamilton.
import re


def run(text):
    return [link.rstrip(".,;:!?") for link in re.findall(r'https?://[^\s<>"()]+', text)]
