# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(name):
    first, *rest = name.split("_")
    return first + "".join(word[:1].upper() + word[1:] for word in rest)
