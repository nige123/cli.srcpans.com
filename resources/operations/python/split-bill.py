# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(pennies, people):
    each, odd = divmod(pennies, people)
    return [each + (place < odd) for place in range(people)]
