# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: parse-csv
def run(text):
    orders, faults, seen = [], [], set()
    for place, (name, quantity) in enumerate(operation("parse-csv")(text)[1:], start=2):
        if name in seen:
            faults.append(f"row {place}: {name} is there twice")
        elif not quantity.isdecimal():
            faults.append(f"row {place}: {quantity} is not a quantity")
        else:
            orders.append({"id": name, "qty": int(quantity)})
        seen.add(name)
    return {"orders": orders, "faults": faults}
