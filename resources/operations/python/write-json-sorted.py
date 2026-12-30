# Copyright Nige Ltd. Author: Nigel Hamilton.
import json


def run(value):
    return json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=False)
