# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: group-by-key, add-decimals
def run(records, by, amount):
    groups = operation("group-by-key")(records, by)
    return {name: operation("add-decimals")([record[amount] for record in group]) for name, group in groups.items()}
