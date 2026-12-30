# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(base, over):
    both = dict(base)
    for name, value in over.items():
        deeper = isinstance(value, dict) and isinstance(base.get(name), dict)
        both[name] = run(base[name], value) if deeper else value
    return both
