# Copyright Nige Ltd. Author: Nigel Hamilton.
from decimal import ROUND_HALF_EVEN, Decimal, InvalidOperation


def run(amount):
    try:
        return str(Decimal(amount).quantize(Decimal("0.01"), rounding=ROUND_HALF_EVEN))
    except InvalidOperation:
        raise ValueError(f"INVALID_AMOUNT: {amount} is not an amount")
