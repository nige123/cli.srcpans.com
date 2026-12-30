# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: parse-csv
import sqlite3


def run(text):
    heading, *rows = operation("parse-csv")(text)
    if any(len(row) != len(heading) for row in rows):
        raise ValueError("UNEVEN_ROWS: a row does not fit the heading")
    with sqlite3.connect(":memory:") as database:
        database.execute("CREATE TABLE loaded (id TEXT, name TEXT)")
        database.executemany("INSERT INTO loaded VALUES (?, ?)", rows)
        return [list(row) for row in database.execute("SELECT id, name FROM loaded ORDER BY rowid")]
