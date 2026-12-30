# Copyright Nige Ltd. Author: Nigel Hamilton.
import json


def refuse(name):
    raise ValueError(f"{name} is not JSON")


def run(text):
    try:
        return json.loads(text, parse_constant=refuse)
    except ValueError as problem:
        raise ValueError(f"INVALID_JSON: {problem}")
