# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(items, size):
    return [items[start:start + size] for start in range(len(items) - size + 1)]
