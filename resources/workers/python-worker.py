"""One question in, one answer out: an operation named here, or one that
travels with srcpans and is handed over as text."""
# Copyright Nige Ltd. Author: Nigel Hamilton.
import csv
import io
import json
import re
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


def shipped(sources):
    """Each operation is a file that defines run().  One may ask for another."""
    ready = {}

    def operation(name):
        if name not in ready:
            space = {"operation": operation, "__name__": name}
            exec(compile(sources[name], f"{name}.py", "exec"), space)
            ready[name] = space["run"]
        return ready[name]

    return operation


def answer_of_shipped(run, inputs):
    try:
        return {"result": run(*inputs)}
    except Exception as problem:
        words = str(problem)
        code = re.match(r"([A-Z][A-Z0-9_]+): (.*)", words, re.S)
        return {"error": code[1], "message": code[2]} if code else {"error": "ADAPTER_FAILED", "message": words}


def main():
    if len(sys.argv) > 1:
        sys.path.insert(0, sys.argv[1])
    question = json.load(sys.stdin)
    if "sources" in question:
        answer, operation = answer_of_shipped, shipped(question["sources"])(question["operation"])
    else:
        answer, operation = answer_to, OPERATIONS[question["operation"]]
    json.dump({"answers": [answer(operation, inputs) for inputs in question["many"]]}, sys.stdout)


main()
