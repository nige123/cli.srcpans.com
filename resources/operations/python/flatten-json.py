# Copyright Nige Ltd. Author: Nigel Hamilton.
def leaves(value, path):
    if isinstance(value, dict):
        inside = value.items()
    elif isinstance(value, list):
        inside = enumerate(value)
    else:
        return {path[1:]: value}
    return {name: leaf for key, inner in inside for name, leaf in leaves(inner, f"{path}.{key}").items()}


def run(value):
    return leaves(value, "")
