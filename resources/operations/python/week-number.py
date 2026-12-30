# Copyright Nige Ltd. Author: Nigel Hamilton.
from datetime import date


def run(day):
    year, week, _ = date.fromisoformat(day).isocalendar()
    return f"{year}-W{week:02d}"
