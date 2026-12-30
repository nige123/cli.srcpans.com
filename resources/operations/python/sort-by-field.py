# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(records, field):
    if any(field not in record for record in records):
        raise ValueError(f"NO_SUCH_FIELD: a record has no {field}")
    return sorted(records, key=lambda record: record[field])
