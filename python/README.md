# Python helpers

| File | Role |
|---|---|
| `campus.py` | The synthetic campus: equipment, faults, and the 15-minute simulator |
| `generate_campus.py` | Writes `datasets/*.csv` and `semantic-models/building.ttl` |
| `load_postgres.py` | Runs `sql/schema.sql` and copies the CSVs |
| `db.py` | Connects to `hvac_learning` |
| `text_table.py` | Prints a small text table from a Python lesson |
| `rdf_terms.py` | Strips N-Triples quotes from Shifty cells |
| `requirements.txt` | Libraries, pinned to the versions this course was run with |

Install:

```bat
py -m venv .venv
.venv\Scripts\activate
py -m pip install -r python\requirements.txt
```

On macOS or Linux, activate with `source .venv/bin/activate`.
