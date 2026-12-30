# Copyright Nige Ltd. Author: Nigel Hamilton.
from itertools import zip_longest

NOTHING = object()


def run(lists):
    return [item for turn in zip_longest(*lists, fillvalue=NOTHING) for item in turn if item is not NOTHING]
