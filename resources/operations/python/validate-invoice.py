# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: add-decimals
def run(invoice):
    total, faults = operation("add-decimals"), []
    for place, line in enumerate(invoice["lines"], start=1):
        should_be = total([line["price"]] * line["qty"])
        if should_be != line["total"]:
            faults.append(f"line {place} should be {should_be}, not {line['total']}")
    whole = total([line["total"] for line in invoice["lines"]])
    if whole != invoice["total"]:
        faults.append(f"the total should be {whole}, not {invoice['total']}")
    return faults
