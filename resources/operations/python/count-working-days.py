# Copyright Nige Ltd. Author: Nigel Hamilton.
from datetime import date, timedelta


def run(start, end, holidays):
    first, last = date.fromisoformat(start), date.fromisoformat(end)
    days = (first + timedelta(days=step) for step in range((last - first).days))
    return sum(day.weekday() < 5 and day.isoformat() not in holidays for day in days)
