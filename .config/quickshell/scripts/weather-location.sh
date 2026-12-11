#!/usr/bin/env python3
# Ask GeoClue for the current position and print: lat lon accuracy
# Keeps the last good position in a small cache for offline use.

import json
import re
import subprocess
import time
from pathlib import Path

AGENT = "/usr/lib/geoclue-2.0/demos/agent"
WHERE = "/usr/lib/geoclue-2.0/demos/where-am-i"
CACHE = Path.home() / ".local/state/quickshell/weather-location.json"

FALLBACK = {"lat": 59.13118, "lon": 10.21665, "accuracy": 25000}


def read_cache():
    try:
        data = json.loads(CACHE.read_text())
        return {
            "lat": float(data["lat"]),
            "lon": float(data["lon"]),
            "accuracy": float(data.get("accuracy", 25000)),
        }
    except Exception:
        return dict(FALLBACK)


def save_cache(location):
    CACHE.parent.mkdir(parents=True, exist_ok=True)
    CACHE.write_text(json.dumps(location))


def parse_location(text):
    best = None

    for block in text.split("New location:")[1:]:
        lat = re.search(r"Latitude:\s*(-?\d+(?:\.\d+)?)", block)
        lon = re.search(r"Longitude:\s*(-?\d+(?:\.\d+)?)", block)
        acc = re.search(r"Accuracy:\s*(\d+)", block)

        if not (lat and lon and acc):
            continue

        candidate = {
            "lat": float(lat.group(1)),
            "lon": float(lon.group(1)),
            "accuracy": float(acc.group(1)),
        }

        if best is None or candidate["accuracy"] < best["accuracy"]:
            best = candidate

    return best


agent = None
location = read_cache()

try:
    agent = subprocess.Popen(
        [AGENT],
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    )
    time.sleep(1)

    try:
        result = subprocess.run(
            [WHERE, "-t", "8", "-a", "8"],
            capture_output=True,
            text=True,
            timeout=12,
        )
        found = parse_location(result.stdout + result.stderr)
        if found is not None:
            location = found
            save_cache(location)
    except (subprocess.TimeoutExpired, OSError):
        pass
finally:
    if agent is not None:
        agent.terminate()
        try:
            agent.wait(timeout=2)
        except subprocess.TimeoutExpired:
            agent.kill()

print(f"{location['lat']} {location['lon']} {int(location['accuracy'])}")
