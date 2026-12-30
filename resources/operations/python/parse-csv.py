# Copyright Nige Ltd. Author: Nigel Hamilton.
import csv
import io


def run(text):
    try:
        return list(csv.reader(io.StringIO(text, newline=""), strict=True))
    except csv.Error as problem:
        raise ValueError(f"INVALID_CSV: {problem}")
