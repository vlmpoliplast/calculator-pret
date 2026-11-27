#!/usr/bin/env python3
"""Asamblează docs/index.html (versiunea GitHub Pages) din calculator-pret.html + shell/."""
import pathlib, re
root = pathlib.Path(__file__).parent
app = (root / "calculator-pret.html").read_text(encoding="utf8")
app = re.sub(r"<title>.*?</title>\n?", "", app, count=1)
app = app.replace('<meta name="claude:viewport-fit-sides" content="cover">\n', "")
out = (root / "shell/head.html").read_text(encoding="utf8") + (root / "shell/auth.html").read_text(encoding="utf8") + app + "\n</body>\n</html>\n"
(root / "docs/index.html").write_text(out, encoding="utf8")
print("docs/index.html", len(out), "bytes")
