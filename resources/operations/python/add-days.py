# Copyright Nige Ltd. Author: Nigel Hamilton.
from datetime import date, timedelta


def run(start, days):
    return (date.fromisoformat(start) + timedelta(days=days)).isoformat()
