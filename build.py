#!/usr/bin/env python3
"""Asamblează docs/index.html (versiunea GitHub Pages) din calculator-pret.html + shell/."""
import hashlib, pathlib, re
root = pathlib.Path(__file__).parent
app = (root / "calculator-pret.html").read_text(encoding="utf8")
app = re.sub(r"<title>.*?</title>\n?", "", app, count=1)
app = app.replace('<meta name="claude:viewport-fit-sides" content="cover">\n', "")
out = (root / "shell/head.html").read_text(encoding="utf8") + (root / "shell/auth.html").read_text(encoding="utf8") + app + "\n</body>\n</html>\n"
(root / "docs/index.html").write_text(out, encoding="utf8")
ver = hashlib.sha1(out.encode("utf8")).hexdigest()[:10]
sw = root / "docs/sw.js"
sw.write_text(re.sub(r'const CACHE = "[^"]*";', f'const CACHE = "calc-{ver}";', sw.read_text(encoding="utf8")), encoding="utf8")
print("docs/index.html", len(out), "bytes")
