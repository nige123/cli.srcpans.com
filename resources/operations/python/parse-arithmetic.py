# Copyright Nige Ltd. Author: Nigel Hamilton.
import ast
import operator

WAYS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul}


def value_of(node):
    if isinstance(node, ast.BinOp) and type(node.op) in WAYS:
        return WAYS[type(node.op)](value_of(node.left), value_of(node.right))
    if isinstance(node, ast.Constant) and type(node.value) is int:
        return node.value
    raise ValueError("INVALID_SUM: that is not a sum")


def run(sum):
    try:
        return value_of(ast.parse(sum.strip(), mode="eval").body)
    except SyntaxError:
        raise ValueError("INVALID_SUM: that is not a sum")
