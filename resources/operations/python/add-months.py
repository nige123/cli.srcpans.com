# Copyright Nige Ltd. Author: Nigel Hamilton.
from calendar import monthrange
from datetime import date


def run(start, months):
    day = date.fromisoformat(start)
    years, month = divmod(day.year * 12 + day.month - 1 + months, 12)
    return date(years, month + 1, min(day.day, monthrange(years, month + 1)[1])).isoformat()
