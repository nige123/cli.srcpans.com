# Copyright Nige Ltd. Author: Nigel Hamilton.
import re
from collections import Counter


def run(text):
    return dict(Counter(re.findall(r"[\w']+", text.lower())))
