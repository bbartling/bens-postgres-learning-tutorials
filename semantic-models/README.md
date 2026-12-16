# Semantic models for Example Campus

`building.ttl` is generated from `python/campus.py`. It describes the same equipment and points as the CSVs, using [Brick Schema](https://brickschema.org/) 1.4.4 class names. Labels on the points are the historian `point_id` values, so a SPARQL result can be joined to `hvac.telemetry`.

`shapes.ttl` is a small SHACL file. Day 45 runs it.

`223p-sketch.ttl` is a short illustration of the ASHRAE 223P idea (equipment has properties). It is not a validated 223P model. The public documentation is at [docs.open223.info](https://docs.open223.info/).

`examples/two_ahus.ttl` is the tiny model Day 46 starts from.

`queries/` holds the SPARQL used in the later days.

Shifty labs live in [`../shifty-labs/`](../shifty-labs/README.md). Those files are the small "missing sensor / two sensors" example, not the full campus.
