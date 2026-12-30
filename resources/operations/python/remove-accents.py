# Copyright Nige Ltd. Author: Nigel Hamilton.
import unicodedata


def run(text):
    apart = unicodedata.normalize("NFD", text)
    return unicodedata.normalize("NFC", "".join(letter for letter in apart if not unicodedata.combining(letter)))
