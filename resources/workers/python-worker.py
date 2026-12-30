"""One question in, one answer out.  Only the operations named here can run."""
# Copyright Nige Ltd. Author: Nigel Hamilton.
import csv
import io
import json
import sys


def chunked(items, size):
    from more_itertools import chunked as upstream
    # The iterator is finished here: nothing of Python's crosses the boundary.
    return [list(group) for group in upstream(items, size, strict=False)]


def read_csv(text):
    try:
        return list(csv.reader(io.StringIO(text, newline=""), strict=True))
    except csv.Error as problem:
        raise Refusal("INVALID_CSV", str(problem))


class Refusal(Exception):
    pass


OPERATIONS = {"more_itertools.chunked": chunked, "csv.reader": read_csv}


def answer_to(operation, inputs):
    try:
        return {"result": operation(*inputs)}
    except Refusal as refusal:
        return {"error": refusal.args[0], "message": refusal.args[1]}


def main():
    if len(sys.argv) > 1:
        sys.path.insert(0, sys.argv[1])
    question = json.load(sys.stdin)
    operation = OPERATIONS[question["operation"]]
    json.dump({"answers": [answer_to(operation, inputs) for inputs in question["many"]]}, sys.stdout)


main()
