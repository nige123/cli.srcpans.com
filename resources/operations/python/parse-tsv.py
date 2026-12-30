# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(text):
    return [line.split("\t") for line in text.splitlines()]
