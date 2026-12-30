"""Regenerate the bundled India location lists in assets/locations.

Source: Local Government Directory (https://lgdirectory.gov.in), read from the
daily mirror at https://ramseraph.github.io/opendata/lgd/.

Usage (from frontend/):
    pip install pyarrow
    python tool/generate_location_data.py
"""

import hashlib
import io
import json
import re
import urllib.request
from pathlib import Path

import pyarrow.parquet as pq

METADATA_URL = "https://ramseraph.github.io/opendata/lgd/data/metadata.json"
OUTPUT = Path(__file__).resolve().parent.parent / "assets" / "locations"

# Urban local bodies that the LGD coverage report does not map to a district.
UNMAPPED_URBAN_BODIES = {
    ("Uttarakhand", "Sultanpur"): "Haridwar",
    ("Uttarakhand", "Dineshpur"): "Udham Singh Nagar",
    ("Uttarakhand", "Ukhimath"): "Rudraprayag",
    ("Uttarakhand", "Tharali"): "Chamoli",
    ("Uttarakhand", "Lambgaon"): "Tehri Garhwal",
    ("Tripura", "Narsingarh"): "West Tripura",
    ("Tripura", "Gandhigram"): "West Tripura",
    ("Tripura", "Kunjaban"): "West Tripura",
    ("Tripura", "Indranagar"): "West Tripura",
    ("Tripura", "Jogendranagar"): "West Tripura",
    ("Tripura", "Badharghat"): "West Tripura",
    ("Telangana", "Nandikonda"): "Nalgonda",
}


def load_metadata():
    with urllib.request.urlopen(METADATA_URL, timeout=60) as response:
        return json.load(response)["datasets"]


def read_rows(datasets, name, columns):
    source = datasets[name]["daily"]["file"]
    with urllib.request.urlopen(source["url"], timeout=300) as response:
        content = response.read()
    if hashlib.sha256(content).hexdigest() != source["sha256"]:
        raise RuntimeError(f"Checksum mismatch for {name}")
    return pq.read_table(io.BytesIO(content), columns=columns).to_pylist()


def clean(name):
    name = re.sub(r"\s+", " ", name or "").strip()
    name = re.sub(r"^Municipal (Council|Committee) ", "", name)
    return name.title() if name.isupper() else name


def add(target, district_code, name):
    name = clean(name)
    if name and district_code in target:
        target[district_code].setdefault(name.casefold(), name)


def write_json(path, value):
    path.write_text(
        json.dumps(value, ensure_ascii=False, separators=(",", ":")) + "\n",
        encoding="utf-8",
        newline="\n",
    )


def main():
    datasets = load_metadata()
    states = read_rows(datasets, "states", ["state_code", "state_name"])
    districts = read_rows(
        datasets,
        "districts",
        ["district_code", "district_name", "state_code", "state_name"],
    )
    cities = {d["district_code"]: {} for d in districts}
    villages = {d["district_code"]: {} for d in districts}

    urban_columns = ["local_body_code", "local_body_name", "district_code"]
    covered = set()
    for row in read_rows(datasets, "statewise_ulbs_coverage", urban_columns):
        covered.add(row["local_body_code"])
        add(cities, row["district_code"], row["local_body_name"])

    district_codes = {
        (d["state_name"], d["district_name"]): d["district_code"] for d in districts
    }
    for row in read_rows(
        datasets,
        "urban_local_bodies",
        ["local_body_code", "local_body_name", "state_name"],
    ):
        if row["local_body_code"] in covered:
            continue
        key = (row["state_name"], row["local_body_name"])
        district = UNMAPPED_URBAN_BODIES.get(key)
        code = district_codes.get((row["state_name"], district))
        if code is None:
            raise RuntimeError(f"Map this urban local body to a district: {key}")
        add(cities, code, row["local_body_name"])

    for row in read_rows(datasets, "villages", ["district_code", "village_name"]):
        add(villages, row["district_code"], row["village_name"])
    for row in read_rows(datasets, "gp_mapping", ["district_code", "local_body_name"]):
        add(villages, row["district_code"], row["local_body_name"])

    OUTPUT.mkdir(parents=True, exist_ok=True)
    index = []
    for state in sorted(states, key=lambda s: s["state_name"]):
        state_districts = sorted(
            (d for d in districts if d["state_code"] == state["state_code"]),
            key=lambda d: d["district_name"],
        )
        index.append(
            {
                "code": state["state_code"],
                "name": clean(state["state_name"]),
                "districts": [
                    {"code": d["district_code"], "name": clean(d["district_name"])}
                    for d in state_districts
                ],
            }
        )
        localities = {}
        for district in state_districts:
            code = district["district_code"]
            localities[code] = {
                "cities": sorted(cities[code].values(), key=str.casefold),
                "villages": sorted(
                    (v for k, v in villages[code].items() if k not in cities[code]),
                    key=str.casefold,
                ),
            }
        write_json(OUTPUT / f"{state['state_code']}.json", localities)
    write_json(OUTPUT / "index.json", {"states": index})

    print(
        f"{len(index)} states/UTs, {len(districts)} districts, "
        f"{sum(map(len, cities.values()))} cities/towns, "
        f"{sum(map(len, villages.values()))} villages/panchayats"
    )


if __name__ == "__main__":
    main()
