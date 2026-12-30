# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(first, second):
    in_first, in_second = set(first), set(second)
    return [[item for item in first if item not in in_second], [item for item in second if item not in in_first]]
