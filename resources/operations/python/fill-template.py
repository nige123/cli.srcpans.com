# Copyright Nige Ltd. Author: Nigel Hamilton.
import re


def run(template, values):
    def value_for(blank):
        if blank[1] not in values:
            raise ValueError(f"MISSING_VALUE: nothing was given for {blank[1]}")
        return values[blank[1]]

    return re.sub(r"\{(\w+)\}", value_for, template)
