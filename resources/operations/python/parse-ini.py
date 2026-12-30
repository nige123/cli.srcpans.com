# Copyright Nige Ltd. Author: Nigel Hamilton.
import configparser


def run(text):
    file = configparser.ConfigParser(interpolation=None, delimiters=("=",))
    file.optionxform = str
    try:
        file.read_string(text)
    except configparser.Error as problem:
        raise ValueError(f"INVALID_INI: {problem}")
    return {name: dict(file[name]) for name in file.sections()}
