"""Small aligned table printer for the Python lessons."""

from __future__ import annotations


def print_table(headers, rows) -> None:
    text_rows = [["" if cell is None else str(cell) for cell in row] for row in rows]
    widths = [len(header) for header in headers]
    for row in text_rows:
        for index, cell in enumerate(row):
            widths[index] = max(widths[index], len(cell))

    def format_row(row):
        return " | ".join(cell.ljust(widths[index]) for index, cell in enumerate(row))

    print(format_row(headers))
    print("-+-".join("-" * width for width in widths))
    for row in text_rows:
        print(format_row(row))
    noun = "row" if len(text_rows) == 1 else "rows"
    print(f"({len(text_rows)} {noun})")
