# Copyright Nige Ltd. Author: Nigel Hamilton.
import sqlite3


def run(rows, wanted):
    with sqlite3.connect(":memory:") as database:
        database.execute("CREATE TABLE person (id TEXT, name TEXT)")
        database.executemany("INSERT INTO person VALUES (?, ?)", rows)
        return [list(row) for row in database.execute("SELECT id, name FROM person WHERE name = ?", (wanted,))]
