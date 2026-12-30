# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: escape-html
def run(rows):
    escaped = operation("escape-html")
    lines = ("<tr>" + "".join(f"<td>{escaped(cell)}</td>" for cell in row) + "</tr>" for row in rows)
    return f"<table>{''.join(lines)}</table>"
