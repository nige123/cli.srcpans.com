# Copyright Nige Ltd. Author: Nigel Hamilton.
from posixpath import commonpath, join, normpath


def run(folder, name):
    path = normpath(join(folder, name))
    if "\0" in name or commonpath([folder, path]) != folder:
        raise ValueError("OUTSIDE: that name leads out of the folder")
    return path
