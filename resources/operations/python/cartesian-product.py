# Copyright Nige Ltd. Author: Nigel Hamilton.
from itertools import product


def run(lists):
    return [list(choice) for choice in product(*lists)]
