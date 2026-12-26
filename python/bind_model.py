"""From a building model to Open-FDD's binding tables, small enough to read. Used by Days 73 and 74.

For each rule (a SHACL shape) and each air handler, count the points that fill each role. The shape says how many there must be.
Open-FDD's own importer does this for all its rules and more vocabularies. The tables it fills are the same.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path

from rdflib import Graph, Namespace, RDF, RDFS, URIRef

ROOT = Path(__file__).resolve().parents[1]
MODEL = ROOT / "semantic-models" / "building.ttl"
NEW_UNIT = ROOT / "semantic-models" / "examples" / "ahu_missing_setpoint.ttl"
SHAPES = ROOT / "semantic-models" / "openfdd_shapes.ttl"

SH = Namespace("http://www.w3.org/ns/shacl#")
BRICK = Namespace("https://brickschema.org/schema/Brick#")
DEG_F = URIRef("http://qudt.org/vocab/unit/DEG_F")


@dataclass(frozen=True)
class Slot:
    """One sh:property of a shape: a role, the class that fills it, and how many are allowed."""

    role: str
    point_class: URIRef
    at_least: int
    at_most: int


def read_shapes(path: Path = SHAPES) -> dict[str, list[Slot]]:
    """Rule id -> its slots, in the order of the role name."""
    graph = Graph().parse(path, format="turtle")
    rules = {}
    for shape in graph.subjects(RDF.type, SH.NodeShape):
        slots = [
            Slot(role=str(graph.value(p, SH.name)),
                 point_class=graph.value(graph.value(p, SH.qualifiedValueShape), SH["class"]),
                 at_least=int(graph.value(p, SH.qualifiedMinCount)),
                 at_most=int(graph.value(p, SH.qualifiedMaxCount)))
            for p in graph.objects(shape, SH.property)
        ]
        rules[str(graph.value(shape, RDFS.label))] = sorted(slots, key=lambda s: s.role)
    return dict(sorted(rules.items()))


def bind(cur, site: str) -> None:
    """Replace this site's rows in fdd.rdf_equipment, fdd.rdf_point_bindings and fdd.rdf_validation_status."""
    model = Graph().parse(MODEL, format="turtle").parse(NEW_UNIT, format="turtle")
    now, version = datetime.now(timezone.utc), "course-1"
    for table in ("rdf_validation_status", "rdf_point_bindings", "rdf_equipment"):
        cur.execute(f"DELETE FROM fdd.{table} WHERE site_id = %s", (site,))
    units = sorted(model.subjects(RDF.type, BRICK.AHU))
    for unit in units:
        label = str(model.value(unit, RDFS.label))
        cur.execute("INSERT INTO fdd.rdf_equipment VALUES (%s, %s, %s, 'AHU', %s, %s, %s)", (site, str(unit), label, label, version, now))
    for rule, slots in read_shapes().items():
        for unit in units:
            missing, doubled = [], []
            for slot in slots:
                found = sorted(p for p in model.objects(unit, BRICK.hasPoint) if (p, RDF.type, slot.point_class) in model)
                if len(found) < slot.at_least:
                    missing.append(slot.role)
                if len(found) > slot.at_most:
                    doubled.append(slot.role)
                point = found[0] if len(found) == 1 else None    # two candidates: nobody guesses
                fahrenheit = point is not None and model.value(point, BRICK.hasUnit) == DEG_F
                target = "DEG_C" if slot.role.startswith("discharge_air") else "bool" if "status" in slot.role else "PERCENT"
                cur.execute(
                    """INSERT INTO fdd.rdf_point_bindings
                           (site_id, equipment_uri, computation_id, role, is_required, point_uri, external_ref_id, binding_scope,
                            target_si_unit, si_scale, si_offset, value_count)
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)""",
                    (site, str(unit), rule, slot.role, slot.at_least > 0, None if point is None else str(point),
                     None if point is None else str(model.value(point, RDFS.label)), "unbound" if point is None else "own",
                     target, 5 / 9 if fahrenheit else 1.0, -32 * 5 / 9 if fahrenheit else 0.0, len(found)))
            conforms = not missing and not doubled
            reason = "MISSING_REQUIRED_ROLE" if missing else "AMBIGUOUS_ROLE_BINDING" if doubled else None
            cur.execute(
                """INSERT INTO fdd.rdf_validation_status
                       (site_id, equipment_uri, computation_id, shape_uri, shape_version, conforms, assessment_status, reason_code,
                        missing_roles, model_hash, validated_at)
                   VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)""",
                (site, str(unit), rule, f"https://example.org/training-campus#{rule}", version, conforms,
                 "ELIGIBLE" if conforms else "NOT_ASSESSED", reason, ", ".join(missing) or None, version, now))
