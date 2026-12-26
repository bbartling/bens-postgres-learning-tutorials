"""Turn Shifty's N-Triples text into values you can join to point_id.

Shifty 0.7 stores every RDF term as text. A label comes back as "AHU-1"
including the quote characters. An IRI comes back as <https://...>.
"""

from __future__ import annotations


def literal_text(term: str | None) -> str | None:
    if term is None:
        return None
    if len(term) >= 2 and term.startswith('"'):
        chars = []
        index = 1
        while index < len(term):
            char = term[index]
            if char == "\\":
                if index + 1 >= len(term):
                    break
                chars.append(term[index + 1])
                index += 2
                continue
            if char == '"':
                return "".join(chars)
            chars.append(char)
            index += 1
    if term.startswith("<") and term.endswith(">"):
        return term[1:-1]
    return term
