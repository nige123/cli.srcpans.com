# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(map):
    names = {}
    for name in sorted(map):
        names.setdefault(map[name], []).append(name)
    return names
