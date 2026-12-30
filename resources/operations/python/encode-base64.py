# Copyright Nige Ltd. Author: Nigel Hamilton.
import base64


def run(text):
    return base64.b64encode(text.encode()).decode()
