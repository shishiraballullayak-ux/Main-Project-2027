"""Regenerate the bundled India location lists in assets/locations.

Sources:
    Cities and villages: Local Government Directory (https://lgdirectory.gov.in),
        read from the daily mirror at https://ramseraph.github.io/opendata/lgd/.
    Rural hamlets: Jal Jeevan Mission habitations, mirrored by
        https://github.com/yashveeeeeeer/india-geodata.
    Localities: post office names from the GeoNames postal code dump
        (https://www.geonames.org, CC BY 4.0).

Usage (from frontend/):
    pip install pyarrow certifi
    python tool/generate_location_data.py
"""

import csv
import hashlib
import io
import json
import re
import ssl
import urllib.request
import zipfile
from collections import Counter, defaultdict
from pathlib import Path

import certifi
import pyarrow.parquet as pq

METADATA_URL = "https://ramseraph.github.io/opendata/lgd/data/metadata.json"
HABITATIONS_URL = (
    "https://github.com/yashveeeeeeer/india-geodata/releases/download/"
    "admin/habitations/JJM.zip"
)
HABITATIONS_SHA256 = "4480fe9a48756708ce27c659366f7a7cfa9a890a1fadf9a3a4c553c13783119f"
POSTAL_URL = "https://download.geonames.org/export/zip/IN.zip"
OUTPUT = Path(__file__).resolve().parent.parent / "assets" / "locations"
# The admin page's district list, for adding verification venues.
ADMIN_OUTPUT = (
    Path(__file__).resolve().parents[2] / "backend" / "public" / "admin" / "districts.json"
)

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
    return json.loads(download(METADATA_URL))["datasets"]


def download(url, sha256=None):
    # certifi avoids failures caused by expired roots in the Windows store.
    context = ssl.create_default_context(cafile=certifi.where())
    with urllib.request.urlopen(url, timeout=600, context=context) as response:
        content = response.read()
    if sha256 and hashlib.sha256(content).hexdigest() != sha256:
        raise RuntimeError(f"Checksum mismatch for {url}")
    return content


def read_rows(datasets, name, columns):
    source = datasets[name]["daily"]["file"]
    content = download(source["url"], source["sha256"])
    return pq.read_table(io.BytesIO(content), columns=columns).to_pylist()


def clean(name):
    name = re.sub(r"\s+", " ", name or "").strip()
    name = re.sub(r"^Municipal (Council|Committee) ", "", name)
    return name.title() if name.isupper() else name


def add(target, district_code, name):
    name = clean(name)
    if name and district_code in target:
        target[district_code].setdefault(name.casefold(), name)


def match_key(name):
    """Compare names ignoring case, spacing, punctuation and a leading "The"."""
    name = re.sub(r"^the ", "", name.strip().casefold()).replace("&", "and")
    return "".join(c for c in name if c.isalnum())


def habitations(content, villages_by_code, district_by_name):
    """Yield (district_code, name) for every rural habitation."""
    with zipfile.ZipFile(io.BytesIO(content)) as archive:

        def rows(name):
            with archive.open(name) as file:
                text = io.TextIOWrapper(file, encoding="utf-8-sig", errors="replace")
                yield from csv.DictReader(text)

        lgd_ids = {
            row["JJM VillageId"]: row["LGD VillageId"]
            for row in rows("lgd_mapping_composed/mapped_vills.csv")
        }
        seen = defaultdict(Counter)
        unlocated = []
        for table in ("habs.csv", "hab_pop.csv"):
            for row in rows(table):
                area = (match_key(row["state_name"]), match_key(row["dist_name"]))
                village = villages_by_code.get(lgd_ids.get(row["village_id"]))
                if village and village[0] == area[0]:
                    seen[area][village[1]] += 1
                    yield village[1], row["hab_name"]
                else:
                    unlocated.append((area, row["hab_name"]))

    # Rows without a usable village code follow the rest of their district.
    for area, name in unlocated:
        if area in seen:
            yield seen[area].most_common(1)[0][0], name
        else:
            yield district_by_name.get(area), name


def post_offices(content, pin_districts, district_by_name):
    """Yield (district_code, name) for every post office locality."""
    with zipfile.ZipFile(io.BytesIO(content)) as archive:
        lines = archive.read("IN.txt").decode("utf-8").splitlines()
    rows = [line.split("\t") for line in lines]

    # GeoNames district names are dated, so learn them from the PIN codes.
    seen = defaultdict(Counter)
    for row in rows:
        codes = pin_districts.get(row[1], {})
        if len(codes) == 1:
            seen[(match_key(row[3]), match_key(row[5]))].update(codes.keys())

    for row in rows:
        area = (match_key(row[3]), match_key(row[5]))
        codes = pin_districts.get(row[1])
        # Delhi's "Central Delhi" is listed as "Central".
        code = district_by_name.get(area) or district_by_name.get(
            (area[0], area[1].removesuffix(area[0]))
        )
        if codes and code not in codes:
            code = codes.most_common(1)[0][0]
        elif code is None and area in seen:
            code = seen[area].most_common(1)[0][0]
        name = re.sub(r"\(.*?\)", " ", row[2])
        yield code, re.sub(r"\s+[HSBG]\.?\s?P?\.?O\.?\s*$", "", name)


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

    villages_by_code = {}
    for row in read_rows(
        datasets,
        "villages",
        ["village_code", "village_name", "state_name", "district_code"],
    ):
        add(villages, row["district_code"], row["village_name"])
        villages_by_code[row["village_code"]] = (
            match_key(row["state_name"]),
            row["district_code"],
        )
    for row in read_rows(datasets, "gp_mapping", ["district_code", "local_body_name"]):
        add(villages, row["district_code"], row["local_body_name"])

    district_by_name = {
        (match_key(state), match_key(district)): code
        for (state, district), code in district_codes.items()
    }
    pin_districts = defaultdict(Counter)
    for row in read_rows(datasets, "pincode_villages", ["pincode", "district_code"]):
        pin_districts[row["pincode"]][row["district_code"]] += 1

    hamlets = {d["district_code"]: {} for d in districts}
    for source in (
        habitations(
            download(HABITATIONS_URL, HABITATIONS_SHA256),
            villages_by_code,
            district_by_name,
        ),
        post_offices(download(POSTAL_URL), pin_districts, district_by_name),
    ):
        for code, name in source:
            name = clean(name)
            if code in hamlets and len(name) <= 150 and any(map(str.isalpha, name)):
                hamlets[code].setdefault(match_key(name), name)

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
            listed_villages = [
                v for k, v in villages[code].items() if k not in cities[code]
            ]
            known = {match_key(v) for v in (*cities[code].values(), *listed_villages)}
            for key in known & hamlets[code].keys():
                del hamlets[code][key]
            localities[code] = {
                "cities": sorted(cities[code].values(), key=str.casefold),
                "villages": sorted(listed_villages, key=str.casefold),
                "hamlets": sorted(hamlets[code].values(), key=str.casefold),
            }
        write_json(OUTPUT / f"{state['state_code']}.json", localities)
    write_json(OUTPUT / "index.json", {"states": index})
    write_json(
        ADMIN_OUTPUT,
        {
            "states": [
                {
                    "name": s["name"],
                    "districts": [{"name": d["name"]} for d in s["districts"]],
                }
                for s in index
            ]
        },
    )

    print(
        f"{len(index)} states/UTs, {len(districts)} districts, "
        f"{sum(map(len, cities.values()))} cities/towns, "
        f"{sum(map(len, villages.values()))} villages/panchayats, "
        f"{sum(map(len, hamlets.values()))} hamlets/localities"
    )


if __name__ == "__main__":
    main()
