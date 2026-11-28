#!/usr/bin/env python3
"""Descarcă cursul BNR al zilei și îl scrie în docs/curs.json (citit de calculator)."""
import json, pathlib, urllib.request, xml.etree.ElementTree as ET
URL = "https://www.bnr.ro/nbrfxrates.xml"
NS = {"b": "http://www.bnr.ro/xsd"}
with urllib.request.urlopen(urllib.request.Request(URL, headers={"User-Agent": "curs-bnr-script"}), timeout=30) as r:
    root = ET.fromstring(r.read())
cube = root.find(".//b:Cube", NS)
rates = {}
for rate in cube.findall("b:Rate", NS):
    mult = int(rate.get("multiplier", "1"))
    rates[rate.get("currency")] = round(float(rate.text) / mult, 6)
out = {"date": cube.get("date"), "EUR": rates["EUR"], "USD": rates.get("USD"), "source": "BNR"}
path = pathlib.Path(__file__).resolve().parents[2] / "docs" / "curs.json"
path.write_text(json.dumps(out, ensure_ascii=False) + "\n", encoding="utf8")
print(out)
