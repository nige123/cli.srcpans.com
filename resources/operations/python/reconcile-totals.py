# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: add-decimals
def negative(amount):
    return amount[1:] if amount.startswith("-") else f"-{amount}"


def run(ours, theirs):
    total = operation("add-decimals")
    our_total, their_total = total(ours), total(theirs)
    return {"ours": our_total, "theirs": their_total, "difference": total([our_total, negative(their_total)])}
