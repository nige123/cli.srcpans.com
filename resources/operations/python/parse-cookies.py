# Copyright Nige Ltd. Author: Nigel Hamilton.
def run(header):
    return [part.strip().split("=", 1) for part in header.split(";") if "=" in part]
