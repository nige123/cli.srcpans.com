# Copyright Nige Ltd. Author: Nigel Hamilton.
import csv
import io


def run(rows):
    page = io.StringIO()
    csv.writer(page, lineterminator="\n").writerows(rows)
    return page.getvalue()
