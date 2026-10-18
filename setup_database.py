# setup_database.py - rebuilds clinical_trial.db from scratch using schema.sql

import sqlite3
import os

DB_PATH = "clinical_trial.db"

def build_database():
    """
    Deletes the old database file (if any) and rebuild it from schema.sql.
    Parameters: none
    Returns: none (prints a row count for each table)
    """

    if os.path.exists(DB_PATH):
        os.remove(DB_PATH)

    db = sqlite3.connect(DB_PATH)
    db.execute("PRAGMA foreign_keys = ON;")
    with open("schema.sql", "r") as file:
        db.executescript(file.read())
    db.commit()

    for table in ["patients","drugs","outcomes","adverse_events"]:
        count = db.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
        print(f"{table}: {count} rows")
    db.close()
    print("Database rebuilt from schema.sql")

if __name__ == "__main__":
    build_database()

