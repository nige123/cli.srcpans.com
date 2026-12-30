# Copyright Nige Ltd. Author: Nigel Hamilton.
import sqlite3


def run(payments):
    database = sqlite3.connect(":memory:")
    database.execute("CREATE TABLE account (name TEXT PRIMARY KEY, held INTEGER CHECK (held >= 0))")
    database.executemany("INSERT INTO account VALUES (?, ?)", [("a", 100), ("b", 100)])
    database.commit()
    try:
        with database:
            for giver, taker, amount in payments:
                database.execute("UPDATE account SET held = held - ? WHERE name = ?", (amount, giver))
                database.execute("UPDATE account SET held = held + ? WHERE name = ?", (amount, taker))
    except sqlite3.IntegrityError:
        pass    # nothing of it was kept
    return dict(database.execute("SELECT name, held FROM account ORDER BY name"))
