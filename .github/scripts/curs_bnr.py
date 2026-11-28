#!/usr/bin/env python3
"""Scrie cursul EUR/lei al zilei în docs/curs.json (citit de calculator).
Sursa principală: BNR. Dacă BNR nu răspunde: BCE (Banca Centrală Europeană)."""
import json, pathlib, sys, time, urllib.request, xml.etree.ElementTree as ET

UA = {"User-Agent": "Mozilla/5.0 (curs-bnr; GitHub Actions)", "Accept": "application/xml,text/xml,*/*"}

def get(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
        return r.read()

def from_bnr():
    last = None
    for url in ["https://www.bnr.ro/nbrfxrates.xml", "https://bnr.ro/nbrfxrates.xml", "http://www.bnr.ro/nbrfxrates.xml"]:
        for attempt in range(2):
            try:
                root = ET.fromstring(get(url))
                ns = {"b": "http://www.bnr.ro/xsd"}
                cube = root.find(".//b:Cube", ns)
                rates = {}
                for rate in cube.findall("b:Rate", ns):
                    rates[rate.get("currency")] = round(float(rate.text) / int(rate.get("multiplier", "1")), 6)
                return {"date": cube.get("date"), "EUR": rates["EUR"], "USD": rates.get("USD"), "source": "BNR"}
            except Exception as e:
                last = f"{url}: {e!r}"
                print("BNR indisponibil ->", last, file=sys.stderr)
                time.sleep(3)
    raise RuntimeError(last)

def from_ecb():
    root = ET.fromstring(get("https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml"))
    ns = {"e": "http://www.ecb.int/vocabulary/2002-08-01/eurofxref"}
    day = root.find(".//e:Cube[@time]", ns)
    ron = float(day.find("e:Cube[@currency='RON']", ns).get("rate"))
    usd = float(day.find("e:Cube[@currency='USD']", ns).get("rate"))
    return {"date": day.get("time"), "EUR": round(ron, 6), "USD": round(ron / usd, 6), "source": "BCE"}

try:
    out = from_bnr()
except Exception as e:
    print("Trec pe cursul BCE, pentru că BNR nu a răspuns:", e, file=sys.stderr)
    out = from_ecb()

path = pathlib.Path(__file__).resolve().parents[2] / "docs" / "curs.json"
path.write_text(json.dumps(out, ensure_ascii=False) + "\n", encoding="utf8")
print(out)
