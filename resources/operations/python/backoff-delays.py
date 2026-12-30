# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(first, factor, limit, count):
    return [min(limit, first * factor**turn) for turn in range(count)]
