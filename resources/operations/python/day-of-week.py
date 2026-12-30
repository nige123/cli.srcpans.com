# Copyright Nige Ltd. Author: Nigel Hamilton.
from datetime import date

DAYS = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]


def run(day):
    return DAYS[date.fromisoformat(day).weekday()]
