# Copyright Nige Ltd. Author: Nigel Hamilton.
from itertools import combinations


def run(items, count):
    return [list(choice) for choice in combinations(items, count)]
