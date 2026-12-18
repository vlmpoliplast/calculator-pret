#!/usr/bin/env python3
"""Apelează funcția ping() din Supabase ca proiectul să nu fie pus pe pauză pentru inactivitate."""
import re, sys, urllib.request, urllib.error, pathlib

cfg = pathlib.Path("docs/config.js").read_text(encoding="utf8")
url = re.search(r'supabaseUrl:\s*"([^"]+)"', cfg).group(1).rstrip("/")
key = re.search(r'supabaseAnonKey:\s*"([^"]+)"', cfg).group(1)
req = urllib.request.Request(url + "/rest/v1/rpc/ping", data=b"{}", method="POST",
                             headers={"apikey": key, "Content-Type": "application/json"})
try:
    with urllib.request.urlopen(req, timeout=60) as r:
        print("Supabase a răspuns:", r.status, r.read().decode()[:100])
except urllib.error.HTTPError as e:
    print("Supabase a răspuns cu eroare:", e.code, e.read().decode()[:300])
    if e.code == 404:
        print("Funcția ping() lipsește: rulați supabase/actualizare-2026-12.sql în SQL Editor.")
    sys.exit(1)
except Exception as e:
    print("Supabase nu răspunde (proiect pus pe pauză?):", e)
    sys.exit(1)
