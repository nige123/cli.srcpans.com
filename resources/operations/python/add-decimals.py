# Copyright Nige Ltd. Author: Nigel Hamilton.
from decimal import Decimal, InvalidOperation


def run(amounts):
    try:
        return str(sum((Decimal(amount) for amount in amounts), Decimal("0.00")))
    except InvalidOperation:
        raise ValueError("INVALID_AMOUNT: that is not an amount")
