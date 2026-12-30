# Copyright Nige Ltd. Author: Nigel Hamilton.
import re


def in_parts(name):
    return [(0, int(part), "") if part.isdigit() else (1, 0, part) for part in re.findall(r"\d+|\D+", name)]


def run(names):
    return sorted(names, key=in_parts)
