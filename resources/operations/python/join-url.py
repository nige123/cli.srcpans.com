# Copyright Nige Ltd. Author: Nigel Hamilton.
from urllib.parse import urljoin


def run(page, link):
    return urljoin(page, link)
