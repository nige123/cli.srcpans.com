# Copyright Nige Ltd. Author: Nigel Hamilton.
import hashlib


def run(content):
    return hashlib.sha256(content.encode()).hexdigest()
