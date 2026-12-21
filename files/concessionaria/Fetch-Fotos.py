#!/usr/bin/env python3
"""
gerar_catalogo.py

Reads catalogo.js (read-only). For each entry whose "foto" is a filename
(e.g. "parkland-71.jpg"), fetches the corresponding image from GTABase
into gta6_catalog/. Does NOT modify catalogo.js.

URL resolution for foto = "parkland-71.jpg" in class "Sedans":
  1) high-res:  /vehicles/sedans/parkland-71.jpg
  2) low-res :  /vehicles/sedans/resized/parkland-71_320x180.jpg

Log (English) lists ONLY entries that ended up with no image.
"""

import os, re, sys, json, time, subprocess, logging

# ============================================================ BOOTSTRAP
try:
    import requests
except ImportError:
    print("[bootstrap] installing requests ...")
    subprocess.check_call([sys.executable, "-m", "pip", "install", "--quiet", "requests"])
    import requests

# ============================================================ LOG
LOG_FILE = "gerar_catalogo.log"

logger = logging.getLogger("gerar_catalogo")
logger.setLevel(logging.DEBUG)

fh = logging.FileHandler(LOG_FILE, mode="w", encoding="utf-8")
fh.setLevel(logging.DEBUG)
fh.setFormatter(logging.Formatter("%(asctime)s | %(levelname)-7s | %(message)s"))

ch = logging.StreamHandler(sys.stdout)
ch.setLevel(logging.INFO)
ch.setFormatter(logging.Formatter("%(message)s"))

logger.addHandler(fh)
logger.addHandler(ch)

def log(msg, level=logging.INFO):
    logger.log(level, msg)

# ============================================================ CONFIG
SITE         = "https://www.gtabase.com"
VEHICLES_DIR = "/images/gta-6/vehicles/"
REFERER      = SITE + "/gta-6/vehicles/"

CATALOGO_JS = "catalogo.js"
OUT_DIR     = "fotos"

# catalog class label -> site class segment
CLASS_TO_SEGMENT = {
    "Supercars": "super",
    "Super":     "super",
    "Sports":    "sports",
    "Bikes":     "cycles",
    "Motorcycles": "motorcycles",
    "Planes":    "planes",
    "Helicopters": "helicopters",
    "Boats":     "boats",
    "Muscle Cars": "muscle",
    "Muscle":    "muscle",
    "Off-Road":  "off-road",
    "Cycles":    "cycles",
    "Commercial": "commercial",
    "Coupes":    "coupes",
    "Emergency": "emergency",
    "Industrial": "industrial",
    "Military":  "military",
    "Sedans":    "sedans",
    "Service":   "service",
    "SUVs":      "suvs",
    "Utility":   "utility",
    "Vans":      "vans",
    "Pickups":   "pickups",
}

HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36",
    "Referer": REFERER,
}

# ============================================================ HELPERS
def high_url(segment, fname):
    """.../vehicles/<segment>/<fname>"""
    return f"{SITE}{VEHICLES_DIR}{segment}/{fname}"

def low_url(segment, fname):
    """.../vehicles/<segment>/resized/<base>_320x180.jpg"""
    base = fname[:-4] if fname.lower().endswith(".jpg") else fname
    return f"{SITE}{VEHICLES_DIR}{segment}/resized/{base}_320x180.jpg"

# ============================================================ 1. catalog (read-only)
src = open(CATALOGO_JS, encoding="utf-8").read()
m = re.search(r"window\.CATALOGO\s*=\s*(\[.*\])\s*;", src, re.S)
if not m:
    raise SystemExit("window.CATALOGO not found in catalogo.js")
catalogo = json.loads(m.group(1))

# ============================================================ 2. download
os.makedirs(OUT_DIR, exist_ok=True)

def baixar(url, slug):
    path = os.path.join(OUT_DIR, slug)
    if os.path.exists(path) and os.path.getsize(path) > 1024:
        return "skip"
    try:
        r = requests.get(url, headers=HEADERS, timeout=30)
    except Exception:
        return "err"
    if r.status_code == 200 and r.headers.get("Content-Type", "").startswith("image/"):
        open(path, "wb").write(r.content)
        return "ok"
    return "fail"

saved_hi = saved_lo = skipped = failed = 0
no_image = []

for e in catalogo:
    foto = e.get("foto")
    if not foto or not isinstance(foto, str) or not foto.lower().endswith(".jpg"):
        no_image.append(e)
        continue

    segment = CLASS_TO_SEGMENT.get(e["classe"])
    if not segment:
        no_image.append(e)
        continue

    hi = high_url(segment, foto)
    lo = low_url(segment, foto)

    res = baixar(hi, foto)
    if res == "skip":
        skipped += 1; continue
    if res == "ok":
        saved_hi += 1; continue

    res = baixar(lo, foto)
    if res == "ok":
        saved_lo += 1
    elif res == "skip":
        skipped += 1
    else:
        failed += 1
        no_image.append(e)
    time.sleep(0.4)

# ============================================================ 3. LOG (English)
log(f"Catalog entries (read-only): {len(catalogo)}")
log(f"Image downloads: high-res={saved_hi}  low-res={saved_lo}  skipped={skipped}  failed={failed}")
log(f"Vehicles without image: {len(no_image)}")
for e in no_image:
    log(f"  [no image]  class={e['classe']!r}  name={e['nome']!r}  foto={e.get('foto')!r}")
if not no_image:
    log("  (none - all catalog vehicles have an image)")

logger.removeHandler(fh)
fh.close()
print(f"\nLog written to: {LOG_FILE}")