"""Synthetic campus used by every lesson.

Nothing in this module is a real building, a client, or a site. The dates are
a fixed January window so every query in the course returns the same rows.

Telemetry is 15-minute building-local time with no time zone, which is how a
lot of BAS historians store trends. Values are temperatures in degrees
Fahrenheit, commands in percent, and status points as 0 or 1.

The generator plants a short list of faults. Those faults are written to
datasets/faults.csv and loaded into hvac.injected_faults so the capstone can
check its work. Try the fault rules before you read that list.
"""

from __future__ import annotations

import zlib
from dataclasses import dataclass
from datetime import datetime, timedelta
from decimal import Decimal, ROUND_HALF_UP
from math import sin, pi

START = datetime(2024, 1, 8, 0, 0, 0)
END = datetime(2024, 1, 29, 0, 0, 0)  # exclusive; last sample is 2024-01-28 23:45
STEP = timedelta(minutes=15)

BRICK = "https://brickschema.org/schema/Brick#"
EX = "https://example.org/training-campus#"
UNIT = "http://qudt.org/vocab/unit/"


def local_name(text: str) -> str:
    """AHU-1.SAT -> AHU_1_SAT, a safe Turtle local name."""
    return text.replace("-", "_").replace(".", "_")


def noise(key: str) -> float:
    """A stable number from 0 to 1. Not random across runs, and not secret."""
    return (zlib.crc32(key.encode("utf-8")) % 10000) / 9999.0


def q2(value: float) -> Decimal:
    return Decimal(f"{value:.6f}").quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)


def timestamps():
    ts = START
    while ts < END:
        yield ts
        ts += STEP


def is_weekend(ts: datetime) -> bool:
    return ts.isoweekday() >= 6


def fan_on(ts: datetime) -> bool:
    """Weekday fan schedule, 06:00 through 17:45. Weekends stay off."""
    return (not is_weekend(ts)) and 6 <= ts.hour < 18


def oat_f(ts: datetime) -> float:
    """Cold-climate January outdoor air. Peak in the afternoon, no city name."""
    hour = ts.hour + ts.minute / 60.0
    day_index = (ts - START).days
    diurnal = 9.0 * sin((hour - 9.0) / 24.0 * 2.0 * pi)
    drift = 4.0 * sin(day_index / 3.5)
    wobble = (noise(f"oat|{ts.isoformat()}") - 0.5) * 1.2
    return 31.0 + diurnal + drift + wobble


def in_sat_fault(ts: datetime) -> bool:
    return ts.date().isoformat() in {"2024-01-18", "2024-01-19"} and 8 <= ts.hour < 16


def in_simul_fault(ts: datetime) -> bool:
    start = datetime(2024, 1, 17, 10, 0, 0)
    end = datetime(2024, 1, 17, 13, 45, 0)
    return start <= ts <= end


def in_stuck_damper(ts: datetime) -> bool:
    start = datetime(2024, 1, 16, 0, 0, 0)
    end = datetime(2024, 1, 18, 23, 45, 0)
    return start <= ts <= end


def in_flatline(ts: datetime) -> bool:
    return ts.date().isoformat() in {"2024-01-22", "2024-01-23"}


GAP_START = datetime(2024, 1, 11, 9, 0, 0)
GAP_END = datetime(2024, 1, 11, 14, 45, 0)
NULL_MAT_TIMES = {
    datetime(2024, 1, 12, 10, 0, 0) + timedelta(minutes=15 * i) for i in range(4)
}


@dataclass(frozen=True)
class PointSpec:
    code: str
    kind: str
    unit: str
    brick_class: str
    description: str


AHU_POINTS = [
    PointSpec("SAT", "supply_air_temp", "°F", "Supply_Air_Temperature_Sensor", "Supply air temperature"),
    PointSpec("RAT", "return_air_temp", "°F", "Return_Air_Temperature_Sensor", "Return air temperature"),
    PointSpec("MAT", "mixed_air_temp", "°F", "Mixed_Air_Temperature_Sensor", "Mixed air temperature"),
    PointSpec("SATSP", "supply_air_temp_sp", "°F", "Supply_Air_Temperature_Setpoint", "Supply air temperature setpoint"),
    PointSpec("CLG", "cooling_valve_cmd", "%", "Cooling_Command", "Cooling valve command"),
    PointSpec("HTG", "heating_valve_cmd", "%", "Heating_Command", "Heating valve command"),
    PointSpec("OAD", "oa_damper_cmd", "%", "Damper_Position_Command", "Outdoor air damper command"),
    PointSpec("FAN", "fan_status", "0/1", "Fan_On_Off_Status", "Supply fan status"),
]

VAV_POINTS = [
    PointSpec("ZT", "zone_air_temp", "°F", "Zone_Air_Temperature_Sensor", "Zone air temperature"),
    PointSpec("DAT", "discharge_air_temp", "°F", "Discharge_Air_Temperature_Sensor", "Discharge air temperature"),
    PointSpec("DMP", "vav_damper_cmd", "%", "Damper_Position_Command", "VAV damper command"),
]

CHILLER_POINTS = [
    PointSpec("CHWS", "chw_supply_temp", "°F", "Chilled_Water_Supply_Temperature_Sensor", "Chilled water supply temperature"),
    PointSpec("CHWR", "chw_return_temp", "°F", "Chilled_Water_Return_Temperature_Sensor", "Chilled water return temperature"),
    PointSpec("STATUS", "run_status", "0/1", "Run_Status", "Chiller run status"),
]

BOILER_POINTS = [
    PointSpec("HWS", "hw_supply_temp", "°F", "Hot_Water_Supply_Temperature_Sensor", "Hot water supply temperature"),
    PointSpec("HWR", "hw_return_temp", "°F", "Hot_Water_Return_Temperature_Sensor", "Hot water return temperature"),
    PointSpec("STATUS", "run_status", "0/1", "Run_Status", "Boiler run status"),
]

SITE_POINTS = [
    PointSpec("OAT", "outside_air_temp", "°F", "Outside_Air_Temperature_Sensor", "Outdoor air temperature"),
]


BUILDINGS = [
    {"building_id": "BLDG-A", "name": "Building A", "floors": 3, "area_sqft": 45000},
    {"building_id": "BLDG-B", "name": "Building B", "floors": 2, "area_sqft": 28000},
]

# parent_equipment_id and building_id use "" for NULL in the CSV.
EQUIPMENT = [
    {
        "equipment_id": "AHU-1",
        "building_id": "BLDG-A",
        "name": "Air Handler 1",
        "equipment_type": "AHU",
        "parent_equipment_id": "",
        "serves": "Floors 1-2",
        "brick_class": "AHU",
    },
    {
        "equipment_id": "AHU-2",
        "building_id": "BLDG-A",
        "name": "Air Handler 2",
        "equipment_type": "AHU",
        "parent_equipment_id": "",
        "serves": "Floor 3",
        "brick_class": "AHU",
    },
    {
        "equipment_id": "AHU-3",
        "building_id": "BLDG-B",
        "name": "Air Handler 3",
        "equipment_type": "AHU",
        "parent_equipment_id": "",
        "serves": "Building B",
        "brick_class": "AHU",
    },
    {
        "equipment_id": "CH-1",
        "building_id": "",
        "name": "Chiller 1",
        "equipment_type": "CHILLER",
        "parent_equipment_id": "",
        "serves": "Campus chilled water",
        "brick_class": "Chiller",
    },
    {
        "equipment_id": "BLR-1",
        "building_id": "",
        "name": "Boiler 1",
        "equipment_type": "BOILER",
        "parent_equipment_id": "",
        "serves": "Campus heating water",
        "brick_class": "Boiler",
    },
    {
        "equipment_id": "SITE",
        "building_id": "",
        "name": "Campus weather",
        "equipment_type": "WEATHER",
        "parent_equipment_id": "",
        "serves": "Outdoor air",
        "brick_class": "Weather_Station",
    },
]

VAVS = [
    ("VAV-A1", "AHU-1", "BLDG-A", "Zone A1", 0.0),
    ("VAV-A2", "AHU-1", "BLDG-A", "Zone A2", 0.2),
    ("VAV-A3", "AHU-1", "BLDG-A", "Zone A3", 3.2),
    ("VAV-A4", "AHU-1", "BLDG-A", "Zone A4", -0.8),
    ("VAV-A5", "AHU-2", "BLDG-A", "Zone A5", 0.4),
    ("VAV-A6", "AHU-2", "BLDG-A", "Zone A6", -0.6),
    ("VAV-B1", "AHU-3", "BLDG-B", "Zone B1", 1.0),
    ("VAV-B2", "AHU-3", "BLDG-B", "Zone B2", -0.4),
    ("VAV-B3", "AHU-3", "BLDG-B", "Zone B3", 0.6),
    ("VAV-B4", "AHU-3", "BLDG-B", "Zone B4", -1.1),
]

for vav_id, parent, building, serves, _bias in VAVS:
    EQUIPMENT.append(
        {
            "equipment_id": vav_id,
            "building_id": building,
            "name": vav_id.replace("-", " "),
            "equipment_type": "VAV",
            "parent_equipment_id": parent,
            "serves": serves,
            "brick_class": "Variable_Air_Volume_Box",
        }
    )


def clip(value: float, low: float, high: float) -> float:
    return max(low, min(high, value))


def point_rows():
    """Yield point dicts in a stable order."""
    grouped = {
        "AHU": AHU_POINTS,
        "VAV": VAV_POINTS,
        "CHILLER": CHILLER_POINTS,
        "BOILER": BOILER_POINTS,
        "WEATHER": SITE_POINTS,
    }
    for eq in EQUIPMENT:
        for spec in grouped[eq["equipment_type"]]:
            yield {
                "point_id": f"{eq['equipment_id']}.{spec.code}",
                "equipment_id": eq["equipment_id"],
                "name": spec.description,
                "kind": spec.kind,
                "unit": spec.unit,
                "brick_class": spec.brick_class,
                "description": f"{spec.description} on {eq['equipment_id']}",
            }


FAULTS = [
    {
        "fault_id": "GAP-AHU1-SAT",
        "rule_family": "DATA_GAP",
        "equipment_id": "AHU-1",
        "point_id": "AHU-1.SAT",
        "starts_at": "2024-01-11 09:00:00",
        "ends_at": "2024-01-11 14:45:00",
        "description": "Supply air temperature rows removed for six hours. The historian has a gap, not a zero.",
    },
    {
        "fault_id": "NULL-AHU2-MAT",
        "rule_family": "NULL_VALUE",
        "equipment_id": "AHU-2",
        "point_id": "AHU-2.MAT",
        "starts_at": "2024-01-12 10:00:00",
        "ends_at": "2024-01-12 10:45:00",
        "description": "Four mixed-air samples stored with a blank value. The row exists; the value does not.",
    },
    {
        "fault_id": "STUCK-AHU3-OAD",
        "rule_family": "STUCK_DAMPER",
        "equipment_id": "AHU-3",
        "point_id": "AHU-3.OAD",
        "starts_at": "2024-01-16 00:00:00",
        "ends_at": "2024-01-18 23:45:00",
        "description": "Outdoor air damper held at exactly 15 percent, including overnight.",
    },
    {
        "fault_id": "SIMUL-AHU2",
        "rule_family": "SIMULTANEOUS_HEAT_COOL",
        "equipment_id": "AHU-2",
        "point_id": "",
        "starts_at": "2024-01-17 10:00:00",
        "ends_at": "2024-01-17 13:45:00",
        "description": "Heating command forced to 45 percent and cooling command forced to 40 percent.",
    },
    {
        "fault_id": "SAT-AHU1",
        "rule_family": "SAT_OUT_OF_RANGE",
        "equipment_id": "AHU-1",
        "point_id": "AHU-1.SAT",
        "starts_at": "2024-01-18 08:00:00",
        "ends_at": "2024-01-19 15:45:00",
        "description": "Supply air held near 67.5 F while the setpoint stays 55 F and the cooling command goes to 100 percent. Hours are 08:00-15:45 on each of those two days, not overnight.",
    },
    {
        "fault_id": "FLAT-VAVA2",
        "rule_family": "SENSOR_FLATLINE",
        "equipment_id": "VAV-A2",
        "point_id": "VAV-A2.ZT",
        "starts_at": "2024-01-22 00:00:00",
        "ends_at": "2024-01-23 23:45:00",
        "description": "Zone temperature stuck at exactly 72.00 F. The damper is still allowed to move.",
    },
]


def build_telemetry():
    """Yield (ts_text, point_id, value_text) with value_text '' for NULL.

    Rows omitted entirely are gaps. Blank values are NULL samples.
    """
    ahus = [eq for eq in EQUIPMENT if eq["equipment_type"] == "AHU"]

    for ts in timestamps():
        iso = ts.isoformat()
        stamp = ts.strftime("%Y-%m-%d %H:%M:%S")
        outdoor = oat_f(ts)
        fan = fan_on(ts)
        yield stamp, "SITE.OAT", f"{q2(outdoor):.2f}"

        sat_by_ahu = {}
        for ahu in ahus:
            ahu_id = ahu["equipment_id"]
            key = f"{ahu_id}|{iso}"
            n = noise(key)
            rat = (74.0 if fan else 69.5) + (n - 0.5) * 0.8
            damper = 0.0 if not fan else 20.0 + (noise(key + "|d") - 0.5) * 2.0
            if ahu_id == "AHU-3" and in_stuck_damper(ts):
                damper = 15.0
            mat = (damper / 100.0) * outdoor + (1.0 - damper / 100.0) * rat
            sat_sp = 55.0 if fan else 62.0
            sat = (55.0 if fan else 68.0) + (noise(key + "|sat") - 0.5) * 0.5
            if fan and outdoor < 55:
                heating = clip((55.0 - outdoor) * (80.0 / 45.0) + (n - 0.5) * 4.0, 0, 100)
            else:
                heating = 0.0
            cooling = clip(noise(key + "|clg") * 2.0, 0, 100) if fan else 0.0

            if ahu_id == "AHU-1" and in_sat_fault(ts):
                sat = 67.5 + (noise(key + "|fault") - 0.5) * 0.4
                cooling = 100.0
                heating = 0.0
            if ahu_id == "AHU-2" and in_simul_fault(ts):
                heating = 45.0
                cooling = 40.0

            sat_by_ahu[ahu_id] = sat
            values = {
                "SAT": None
                if (ahu_id == "AHU-1" and GAP_START <= ts <= GAP_END)
                else sat,
                "RAT": rat,
                "MAT": None if (ahu_id == "AHU-2" and ts in NULL_MAT_TIMES) else mat,
                "SATSP": sat_sp,
                "CLG": cooling,
                "HTG": heating,
                "OAD": damper,
                "FAN": 1.0 if fan else 0.0,
            }
            # A gap is a missing row. A NULL is a present row with no value.
            # SAT gap: skip the SAT point only.
            for spec in AHU_POINTS:
                if spec.code == "SAT" and values["SAT"] is None and ahu_id == "AHU-1" and GAP_START <= ts <= GAP_END:
                    continue
                raw = values[spec.code]
                text = "" if raw is None else f"{q2(raw):.2f}"
                yield stamp, f"{ahu_id}.{spec.code}", text

        for vav_id, parent, _building, _serves, bias in VAVS:
            parent_sat = sat_by_ahu[parent]
            fan_v = fan_on(ts)
            if vav_id == "VAV-A2" and in_flatline(ts):
                zone = 72.0
            else:
                hour = ts.hour + ts.minute / 60.0
                wave = 0.6 * sin((hour - 8.0) / 24.0 * 2.0 * pi)
                wobble = (noise(f"{vav_id}|{iso}") - 0.5) * 0.7
                zone = (72.0 if fan_v else 69.0) + bias + wave + wobble
            if fan_v:
                damper = clip(15.0 + (zone - 72.0) * 8.0, 10.0, 90.0)
                dat = parent_sat + 0.4
            else:
                damper = 0.0
                dat = zone
            # Flatline affects only the zone sensor. The damper still moves,
            # which is the clue that the sensor is stuck.
            if vav_id == "VAV-A2" and in_flatline(ts):
                true_zone = (72.0 if fan_v else 69.0) + bias
                if fan_v:
                    damper = clip(15.0 + (true_zone - 72.0) * 8.0, 10.0, 90.0)
            yield stamp, f"{vav_id}.ZT", f"{q2(zone):.2f}"
            yield stamp, f"{vav_id}.DAT", f"{q2(dat):.2f}"
            yield stamp, f"{vav_id}.DMP", f"{q2(damper):.2f}"

        chiller_on = (not is_weekend(ts)) and 8 <= ts.hour < 17
        if chiller_on:
            chws = 44.0 + (noise(f"chws|{iso}") - 0.5) * 0.4
            chwr = 53.0 + (noise(f"chwr|{iso}") - 0.5) * 0.6
            status = 1.0
        else:
            chws = 66.0 + (noise(f"chws|{iso}") - 0.5) * 0.4
            chwr = 67.0 + (noise(f"chwr|{iso}") - 0.5) * 0.4
            status = 0.0
        yield stamp, "CH-1.CHWS", f"{q2(chws):.2f}"
        yield stamp, "CH-1.CHWR", f"{q2(chwr):.2f}"
        yield stamp, "CH-1.STATUS", f"{q2(status):.2f}"

        boiler_on = (not is_weekend(ts)) and 5 <= ts.hour < 18
        if boiler_on:
            hws = clip(160.0 + (40.0 - outdoor) * 0.25, 150.0, 180.0)
            hwr = hws - 18.0
            status = 1.0
        else:
            hws = 95.0
            hwr = 90.0
            status = 0.0
        yield stamp, "BLR-1.HWS", f"{q2(hws):.2f}"
        yield stamp, "BLR-1.HWR", f"{q2(hwr):.2f}"
        yield stamp, "BLR-1.STATUS", f"{q2(status):.2f}"
