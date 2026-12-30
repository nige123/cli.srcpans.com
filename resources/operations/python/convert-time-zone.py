# Copyright Nige Ltd. Author: Nigel Hamilton.
from datetime import datetime
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError


def run(time, zone):
    try:
        return datetime.fromisoformat(time).astimezone(ZoneInfo(zone)).isoformat()
    except ZoneInfoNotFoundError:
        raise ValueError(f"UNKNOWN_ZONE: there is no zone called {zone}")
