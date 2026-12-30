# Copyright Nige Ltd. Author: Nigel Hamilton.
from datetime import date


def run(start, end):
    return (date.fromisoformat(end) - date.fromisoformat(start)).days
