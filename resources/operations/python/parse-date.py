# Copyright Nige Ltd. Author: Nigel Hamilton.
from datetime import datetime


def run(text):
    for shape in ("%Y-%m-%d", "%d/%m/%Y"):
        try:
            return datetime.strptime(text.strip(), shape).date().isoformat()
        except ValueError:
            continue
    raise ValueError("INVALID_DATE: there is no such day")
