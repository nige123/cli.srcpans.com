# Copyright Nige Ltd. Author: Nigel Hamilton.
def parts_of(version):
    release, _, before = version.partition("-")
    led_up = [(0, int(part), "") if part.isdigit() else (1, 0, part) for part in before.split(".") if part]
    return [int(part) for part in release.split(".")], not before, led_up


def run(first, second):
    one, two = parts_of(first), parts_of(second)
    return (one > two) - (one < two)
