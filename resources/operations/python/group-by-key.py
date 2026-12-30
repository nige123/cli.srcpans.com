# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(records, field):
    groups = {}
    for record in records:
        if field not in record:
            raise ValueError(f"NO_SUCH_FIELD: a record has no {field}")
        groups.setdefault(record[field], []).append(record)
    return groups
