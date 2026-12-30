# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(rows):
    try:
        return [list(column) for column in zip(*rows, strict=True)]
    except ValueError:
        raise ValueError("UNEVEN_ROWS: the rows are not all one length")
