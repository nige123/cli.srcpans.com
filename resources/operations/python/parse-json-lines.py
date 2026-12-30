# Copyright Nige Ltd. Author: Nigel Hamilton.
import json


def run(text):
    values = []
    for number, line in enumerate(text.splitlines(), start=1):
        if not line.strip():
            continue
        try:
            values.append(json.loads(line))
        except ValueError:
            raise ValueError(f"INVALID_JSON: line {number} is not JSON")
    return values
