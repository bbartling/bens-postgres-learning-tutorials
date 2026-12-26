"""Day 73. Fill the binding tables from the building model, and check the verdict with pyshacl."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from pyshacl import validate
from rdflib import RDFS, Graph

from bind_model import MODEL, NEW_UNIT, SH, SHAPES, bind
from db import connect
from setup_openfdd import SITE


def main() -> None:
    with connect() as conn, conn.cursor() as cur:
        bind(cur, SITE)
        cur.execute("SELECT count(*) FROM fdd.rdf_equipment WHERE site_id = %s", (SITE,))
        print("air handlers in the model:", cur.fetchone()[0])
        cur.execute("SELECT count(*) FROM fdd.rdf_point_bindings WHERE site_id = %s", (SITE,))
        print("binding rows:", cur.fetchone()[0])
        cur.execute(
            """SELECT DISTINCT e.equipment_id FROM fdd.rdf_validation_status AS v
               JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
               WHERE v.site_id = %s AND NOT v.conforms ORDER BY 1""", (SITE,))
        ours = [row[0] for row in cur.fetchall()]

    model = Graph().parse(MODEL, format="turtle").parse(NEW_UNIT, format="turtle")
    conforms, report, _ = validate(model, shacl_graph=Graph().parse(SHAPES, format="turtle"))
    theirs = sorted({str(model.value(unit, RDFS.label)) for unit in report.objects(None, SH.focusNode)})
    print("not ready, our count:", ours)
    print("not ready, pyshacl:  ", theirs)
    print("agree:", ours == theirs and not conforms)


if __name__ == "__main__":
    main()
