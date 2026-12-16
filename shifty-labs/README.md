# Shifty labs

Days 46 through 50 turn a graph into a table you can join to telemetry. Each day teaches the idea in PostgreSQL first. The Python half of days 47 through 50 then does it with [Shifty](https://shifty.gtf.fyi), Gabe Fierro's library for building tables from SHACL shapes and SPARQL results.

Install the pinned package from `python/requirements.txt`. The distribution name is `pyshifty`. The import name is `shifty`. These labs were run on 0.7.0.

```python
from shifty.experimental.result_database import ResultDatabase
```

The result-database feature is experimental, and it writes SQLite, not PostgreSQL. In 0.7.0 a shape table has one row per focus node. A property column is filled only when exactly one value matches. Zero matches or several matches leave that column empty. Every qualifying value is still stored in `_shifty_result_values`, and `_shifty_result_binding_status` says whether the binding passed. The page at <https://shifty.gtf.fyi/experimental/result-database/advanced.html> is the experimental documentation. It has described a multi-row layout. These labs follow the 0.7.0 code that was installed and run here, because that is the code a reader gets when they install the pin. A later release can change it.

`add_query_table` turns a SPARQL `SELECT` into a SQLite table. Each variable becomes a column. Values are stored as N-Triples text, so a label comes back as `"AHU-1"`, quotes included. `python/rdf_terms.py` strips a plain literal before the text will equal a `point_id`.

The SQLite files are written under `build/shifty/`. That folder is gitignored. Run the day script. It creates the file.

## Files

| File | What it is |
|---|---|
| [ahu_cases.ttl](ahu_cases.ttl) | Three air handlers that are not the campus. AHU1 has one supply sensor. AHU2 has none. AHU3 has two. |
| [ahu_shape.ttl](ahu_shape.ttl) | A SHACL shape asking for exactly one supply-air temperature sensor. `sh:name` becomes the column name. |
| [lab46_sparql_to_sql.py](lab46_sparql_to_sql.py) | Same script as [Day 46](../day046/README.md). SPARQL, then a join. No Shifty yet. |
| [lab47_shape_table.py](lab47_shape_table.py) | [Day 47](../day047/README.md). Shape table in SQLite. |
| [lab48_query_table.py](lab48_query_table.py) | [Day 48](../day048/README.md). `add_query_table` on the campus model. |
| [lab49_missing_and_multiple.py](lab49_missing_and_multiple.py) | [Day 49](../day049/README.md). The missing sensor and the two-sensor case. |
| [lab50_refresh_and_load.py](lab50_refresh_and_load.py) | [Day 50](../day050/README.md). Refresh after the model changes, then load PostgreSQL and join telemetry. |

`ahu_cases.ttl` stays broken on purpose. Day 50 writes a repaired copy under `build/` and refreshes against that copy. The file in this folder is still the one with a hole in AHU2.
