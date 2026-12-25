from pathlib import Path
import sqlite3
from datetime import datetime

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "database" / "Disaster_Resources_DB.db"
QUERIES_PATH = ROOT / "database" / "queries.sql"
OBJECTS_PATH = ROOT / "database" / "implementation_objects.sql"
LOG_DIR = ROOT / "docs"
LOG_PATH = LOG_DIR / "query_execution_log.txt"


def split_sql_file(sql_text):
    """Split a SQL script into statements while keeping preceding comments."""
    statements = []
    pending_comments = []
    buffer = []

    for line in sql_text.splitlines(keepends=True):
        stripped = line.strip()

        # Ignore Markdown fences if they were accidentally saved in the SQL file.
        if not buffer and stripped.startswith("```"):
            continue

        if not buffer and stripped.startswith("--"):
            pending_comments.append(stripped[2:].strip())
            continue

        if not buffer and not stripped:
            continue

        buffer.append(line)
        current = "".join(buffer)

        if sqlite3.complete_statement(current):
            statement = current.strip()
            if statement:
                statements.append((pending_comments[:], statement))
            pending_comments.clear()
            buffer.clear()

    remaining = "".join(buffer).strip()
    if remaining:
        statements.append((pending_comments[:], remaining))

    return statements


def format_rows(cursor):
    rows = cursor.fetchall()
    columns = [description[0] for description in cursor.description]

    if not rows:
        return "No rows returned."

    values = [
        [str(row[column]) if row[column] is not None else "NULL"
         for column in columns]
        for row in rows
    ]

    widths = [
        max(len(columns[index]), *(len(row[index]) for row in values))
        for index in range(len(columns))
    ]

    header = " | ".join(
        columns[index].ljust(widths[index])
        for index in range(len(columns))
    )
    divider = "-+-".join("-" * widths[index] for index in range(len(columns)))
    body = [
        " | ".join(
            row[index].ljust(widths[index])
            for index in range(len(columns))
        )
        for row in values
    ]

    return "\n".join(
        [header, divider, *body, f"\nRows returned: {len(rows)}"]
    )


def main():
    for required_file in (DB_PATH, QUERIES_PATH, OBJECTS_PATH):
        if not required_file.exists():
            raise FileNotFoundError(f"Required file not found: {required_file}")

    LOG_DIR.mkdir(parents=True, exist_ok=True)

    connection = sqlite3.connect(DB_PATH)
    connection.row_factory = sqlite3.Row
    connection.execute("PRAGMA foreign_keys = ON")

    try:
        with LOG_PATH.open("w", encoding="utf-8") as log:
            log.write("DISASTER RELIEF MANAGEMENT SYSTEM\n")
            log.write("SQL QUERY EXECUTION LOG\n")
            log.write(
                f"Execution date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n"
            )
            log.write(f"Database: {DB_PATH}\n")
            log.write(f"SQL file: {QUERIES_PATH}\n")
            log.write("=" * 90 + "\n\n")

            # Install the views and triggers before running the SQL queries.
            log.write("SETUP: Installing database views and triggers\n")
            connection.executescript(
                OBJECTS_PATH.read_text(encoding="utf-8")
            )
            log.write("Setup completed successfully.\n\n")

            sql_text = QUERIES_PATH.read_text(encoding="utf-8")
            statements = split_sql_file(sql_text)

            for number, (comments, statement) in enumerate(statements, start=1):
                label_parts = [comment for comment in comments if comment]
                label = (
                    " / ".join(label_parts)
                    if label_parts
                    else f"SQL Statement {number}"
                )

                log.write("=" * 90 + "\n")
                log.write(f"STATEMENT {number}: {label}\n")
                log.write("-" * 90 + "\n")
                log.write("QUERY RUN:\n")
                log.write(statement + "\n\n")

                try:
                    cursor = connection.execute(statement)

                    if cursor.description is not None:
                        log.write("OUTPUT:\n")
                        log.write(format_rows(cursor) + "\n")
                    else:
                        connection.commit()
                        log.write(
                            f"Execution successful. Rows affected: {cursor.rowcount}\n"
                        )

                except sqlite3.Error as error:
                    connection.rollback()
                    log.write(f"EXECUTION ERROR: {error}\n")

                log.write("\n")

            log.write("=" * 90 + "\n")
            log.write(
                f"Execution finished: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n"
            )

    finally:
        connection.close()

    print(f"Query execution log saved to:\n{LOG_PATH}")


if __name__ == "__main__":
    main()
