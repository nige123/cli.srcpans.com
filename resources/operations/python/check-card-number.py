# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(number):
    digits = number.replace(" ", "")
    if not (digits.isascii() and digits.isdigit()):
        return False
    worth = [int(digit) * (2 if place % 2 else 1) for place, digit in enumerate(reversed(digits))]
    return sum(value - 9 if value > 9 else value for value in worth) % 10 == 0
