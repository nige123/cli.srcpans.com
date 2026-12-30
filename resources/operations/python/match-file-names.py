# Copyright Nige Ltd. Author: Nigel Hamilton.
from fnmatch import fnmatchcase


def run(names, pattern):
    return [name for name in names if fnmatchcase(name, pattern)]
