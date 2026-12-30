# Copyright Nige Ltd. Author: Nigel Hamilton.
import textwrap


def run(text, width):
    return textwrap.wrap(text, width, break_long_words=False, break_on_hyphens=False)
