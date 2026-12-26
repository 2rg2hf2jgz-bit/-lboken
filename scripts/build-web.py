#!/usr/bin/env python3
"""Bygger den installerbara webbappen i dist/ från index.html och webapp/.

Användning:  python3 scripts/build-web.py
Miljövariabler (valfria): SUPABASE_URL, SUPABASE_KEY – slår på vänfunktionen.
"""
import hashlib, json, os, pathlib, shutil, sys

root = pathlib.Path(__file__).resolve().parent.parent
src, assets, out = root / "index.html", root / "webapp", root / "dist"
html = src.read_text(encoding="utf-8")

head = """<link rel="manifest" href="manifest.webmanifest">
<link rel="apple-touch-icon" href="apple-touch-icon.png">
<link rel="icon" type="image/png" sizes="192x192" href="icon-192.png">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="Ölboken">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<script src="config.js"></script>
</head>"""
sw = """<script>if('serviceWorker' in navigator)addEventListener('load',()=>navigator.serviceWorker.register('sw.js').catch(()=>{}))</script>
</body>"""
for marker in ("</head>", "</body>"):
    if html.count(marker) != 1:
        sys.exit(f"Hittar inte exakt en {marker} i index.html")
html = html.replace("</head>", head).replace("</body>", sw)

if out.exists():
    shutil.rmtree(out)
shutil.copytree(assets, out)
(out / "index.html").write_text(html, encoding="utf-8")

url, key = os.environ.get("SUPABASE_URL", "").strip(), os.environ.get("SUPABASE_KEY", "").strip()
if url or key:
    if not url.startswith("https://") or not key:
        sys.exit("SUPABASE_URL måste börja med https:// och SUPABASE_KEY får inte vara tom")
    (out / "config.js").write_text(
        "window.OLBOKEN_WEB = true;\nwindow.OLBOKEN_SUPABASE = "
        + json.dumps({"url": url, "key": key}).replace("<", "\\u003c") + ";\n", encoding="utf-8")

digest = hashlib.sha256(b"".join(p.read_bytes() for p in sorted(out.iterdir()) if p.is_file())).hexdigest()[:12]
swp = out / "sw.js"
swp.write_text(swp.read_text(encoding="utf-8").replace("__VERSION__", digest), encoding="utf-8")
(out / ".nojekyll").write_text("")
print(f"Klart: {out} (version {digest}, vänner {'på' if url else 'av'})")
