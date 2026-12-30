# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: write-csv
import sqlite3


def run(rows):
    with sqlite3.connect(":memory:") as database:
        database.execute("CREATE TABLE person (id TEXT, name TEXT)")
        database.executemany("INSERT INTO person VALUES (?, ?)", rows)
        found = database.execute("SELECT id, name FROM person ORDER BY id")
        heading = [column[0] for column in found.description]
        return operation("write-csv")([heading, *found])
