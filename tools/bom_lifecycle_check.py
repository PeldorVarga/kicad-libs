#!/usr/bin/env python3
"""
BOM lifecycle checker — Digi-Key + Mouser.

Reads manufacturer part numbers from the BOM spreadsheet and queries each
distributor's API for the authoritative lifecycle/product-status field:
    - Digi-Key : Product Information V4  -> Product.ProductStatus.Status
    - Mouser   : Search API v1           -> Parts[].LifecycleStatus

Any line that is not clearly "Active" on both is flagged.

Credentials are read from an env file (default ~/.config/parts-api.env) or the
process environment:
    DIGIKEY_CLIENT_ID, DIGIKEY_CLIENT_SECRET, MOUSER_API_KEY

Usage:
    tools/bom_lifecycle_check.py path/to/bom.xlsx

The BOM must be .xlsx. Convert legacy .xls first, e.g.:
    libreoffice --headless --convert-to xlsx "bom.xls" --outdir /tmp

Expected columns (header row auto-detected, leading title rows tolerated):
    ITEM, REF DES, DESCRIPTION, MANUFACTURER, and an MPN column named either
    "MPN" or "PART NO." Bare-PCB / house part numbers are skipped automatically.

Output:
    - a status table on stdout
    - a CSV written next to the BOM (<bom>_lifecycle.csv)

Only the Python standard library is used, plus openpyxl for reading the .xlsx.
"""

import csv
import json
import os
import sys
import time
import urllib.parse
import urllib.request
import urllib.error

ENV_FILE = os.path.expanduser("~/.config/parts-api.env")

DIGIKEY_TOKEN_URL = "https://api.digikey.com/v1/oauth2/token"
DIGIKEY_DETAILS_URL = "https://api.digikey.com/products/v4/search/{pn}/productdetails"
DIGIKEY_KEYWORD_URL = "https://api.digikey.com/products/v4/search/keyword"
MOUSER_SEARCH_URL = "https://api.mouser.com/api/v1/search/partnumber?apiKey={key}"

# Politeness delays (both free tiers throttle bursts).
DIGIKEY_DELAY = 0.3
MOUSER_DELAY = 1.0


# --------------------------------------------------------------------------- #
# Credentials
# --------------------------------------------------------------------------- #
def load_env(path=ENV_FILE):
    """Load KEY=VALUE lines from the env file into os.environ (without clobbering
    anything already exported)."""
    if not os.path.exists(path):
        return
    with open(path) as fh:
        for line in fh:
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, _, val = line.partition("=")
            key, val = key.strip(), val.strip().strip('"').strip("'")
            os.environ.setdefault(key, val)


def require(name):
    val = os.environ.get(name)
    if not val:
        sys.exit(
            f"ERROR: {name} not set. Add it to {ENV_FILE} (KEY=VALUE) or export it."
        )
    return val


# --------------------------------------------------------------------------- #
# HTTP helper
# --------------------------------------------------------------------------- #
def http(url, *, method="GET", headers=None, data=None, timeout=30):
    """Return (status_code, parsed_json_or_text). Never raises on HTTP errors."""
    if isinstance(data, (dict, list)):
        data = json.dumps(data).encode()
    req = urllib.request.Request(url, data=data, method=method, headers=headers or {})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            body = resp.read().decode("utf-8", "replace")
            code = resp.getcode()
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8", "replace")
        code = e.code
    except Exception as e:  # noqa: BLE001 - network/timeout/etc.
        return 0, str(e)
    try:
        return code, json.loads(body)
    except ValueError:
        return code, body


# --------------------------------------------------------------------------- #
# Digi-Key
# --------------------------------------------------------------------------- #
def digikey_token(client_id, client_secret):
    body = urllib.parse.urlencode(
        {
            "client_id": client_id,
            "client_secret": client_secret,
            "grant_type": "client_credentials",
        }
    ).encode()
    code, payload = http(
        DIGIKEY_TOKEN_URL,
        method="POST",
        headers={"Content-Type": "application/x-www-form-urlencoded"},
        data=body,
    )
    if code != 200 or not isinstance(payload, dict) or "access_token" not in payload:
        sys.exit(f"ERROR: Digi-Key auth failed (HTTP {code}): {payload}")
    return payload["access_token"]


def _dk_headers(token, client_id):
    return {
        "Authorization": f"Bearer {token}",
        "X-DIGIKEY-Client-Id": client_id,
        "X-DIGIKEY-Locale-Site": "US",
        "X-DIGIKEY-Locale-Language": "en",
        "X-DIGIKEY-Locale-Currency": "USD",
        "Accept": "application/json",
        "Content-Type": "application/json",
    }


def _norm(s):
    """Normalize an MPN for loose comparison: alphanumerics only, uppercase,
    leading zeros stripped (handles 'ERJ-3EKF1000V' vs 'ERJ3EKF1000V' and
    '0022288072' vs '22288072')."""
    return "".join(ch for ch in (s or "").upper() if ch.isalnum()).lstrip("0")


def digikey_keyword(mpn, token, client_id):
    """Fuzzy fallback. Returns (status, matched_mpn, note)."""
    code, payload = http(
        DIGIKEY_KEYWORD_URL,
        method="POST",
        headers=_dk_headers(token, client_id),
        data={"Keywords": mpn, "Limit": 5},
    )
    if code != 200 or not isinstance(payload, dict):
        return f"ERR HTTP {code}", "", str(payload)[:120]

    exact = payload.get("ExactMatches") or []
    products = payload.get("Products") or []
    count = payload.get("ProductsCount") or 0

    def status_of(p):
        return (p.get("ProductStatus") or {}).get("Status") or "Unknown"

    # 1) True exact match reported by Digi-Key.
    if exact:
        p = exact[0]
        return status_of(p), p.get("ManufacturerProductNumber", ""), "exact"

    if products:
        top = products[0]
        top_mpn = top.get("ManufacturerProductNumber", "")
        # 2) Normalized match (dash/leading-zero formatting differences).
        if _norm(top_mpn) == _norm(mpn):
            return status_of(top), top_mpn, "reformatted"
        # 3) Tight result set (<=2) -> almost certainly a manufacturer rename.
        if count <= 2:
            return status_of(top), top_mpn, "renamed?"
        # 4) Many loose results, none matching -> not really carried.
        return "No DK match", "", f"{count} fuzzy results, none match"

    return "Not found", "", ""


def digikey_status(mpn, token, client_id):
    """Authoritative exact lookup, with keyword fallback for format/rename
    mismatches. Returns (status, matched_mpn, note)."""
    url = DIGIKEY_DETAILS_URL.format(pn=urllib.parse.quote(mpn, safe=""))
    code, payload = http(url, headers=_dk_headers(token, client_id))
    if code == 200 and isinstance(payload, dict):
        product = payload.get("Product") or {}
        status = (product.get("ProductStatus") or {}).get("Status", "") or "Unknown"
        matched = product.get("ManufacturerProductNumber", "") or mpn
        return status, matched, ""
    if code in (401, 403):
        return f"ERR HTTP {code}", "", str(payload)[:120]
    # 404 (and anything else) -> try the fuzzy keyword endpoint.
    return digikey_keyword(mpn, token, client_id)


# --------------------------------------------------------------------------- #
# Mouser
# --------------------------------------------------------------------------- #
def _mouser_query(mpn, api_key, option):
    url = MOUSER_SEARCH_URL.format(key=urllib.parse.quote(api_key, safe=""))
    body = {"SearchByPartRequest": {"mouserPartNumber": mpn, "partSearchOptions": option}}
    code, payload = http(
        url,
        method="POST",
        headers={"Content-Type": "application/json", "Accept": "application/json"},
        data=body,
    )
    if code != 200 or not isinstance(payload, dict):
        return None, f"ERR HTTP {code}"
    errs = payload.get("Errors") or []
    if errs:
        return None, "API error: " + json.dumps(errs)[:100]
    return (payload.get("SearchResults") or {}).get("Parts") or [], ""


def mouser_status(mpn, api_key):
    """Return (lifecycle_status, matched_mpn, availability). Tries an exact
    search first, then a broad search, picking the normalized MPN match."""
    parts, err = _mouser_query(mpn, api_key, "Exact")
    if err:
        return err, "", ""
    if not parts:
        # broaden the search (handles formatting Mouser's "Exact" won't bridge)
        parts, err = _mouser_query(mpn, api_key, "None")
        if err:
            return err, "", ""

    if not parts:
        return "Not found", "", ""

    match = None
    for p in parts:
        if _norm(p.get("ManufacturerPartNumber")) == _norm(mpn):
            match = p
            break
    if match is None:
        match = parts[0]

    matched_mpn = (match.get("ManufacturerPartNumber") or "").strip()
    life = (match.get("LifecycleStatus") or "").strip()
    avail = (match.get("Availability") or "").strip()
    if not life:
        # Mouser frequently leaves LifecycleStatus blank for in-production parts.
        life = "(blank)"
    return life, matched_mpn, avail


# --------------------------------------------------------------------------- #
# BOM parsing
# --------------------------------------------------------------------------- #
import re

# House / fabricated part numbers like 029-0495, A29-0494, 048-0447 (not real MPNs).
HOUSE_PN_RE = re.compile(r"^[A-Za-z]?\d{2,3}-\d{3,4}$")


def read_bom(path):
    import openpyxl

    wb = openpyxl.load_workbook(path, data_only=True)
    ws = wb.active
    rows = list(ws.iter_rows(values_only=True))

    # Locate the header row (some BOMs have leading blank/title rows).
    hdr_idx = None
    for i, r in enumerate(rows):
        cells = [str(c).strip().upper() if c else "" for c in r]
        if "ITEM" in cells and any(c.startswith("PART NO") or c == "MPN" for c in cells):
            hdr_idx = i
            break
    if hdr_idx is None:
        sys.exit(f"ERROR: could not find a header row (ITEM / PART NO. / MPN) in {path}")
    header = [str(c).strip().upper() if c else "" for c in rows[hdr_idx]]

    def col(*names):
        for n in names:
            if n in header:
                return header.index(n)
        return None

    i_item = col("ITEM")
    i_ref = col("REF DES", "REFDES", "REFERENCE")
    i_pn = col("MPN", "PART NO.", "PART NO")
    i_mfr = col("MANUFACTURER", "MFR")
    i_desc = col("DESCRIPTION")

    parts = []
    for r in rows[hdr_idx + 1:]:
        pn = r[i_pn] if i_pn is not None else None
        if not pn:
            continue
        pn = str(pn).strip()
        # skip internal/house part numbers like 029-0495 or A29-0494 (bare PCB)
        if HOUSE_PN_RE.match(pn):
            continue
        # skip bare-PCB rows (fab part numbers aren't distributor-stocked)
        desc = str(r[i_desc]).strip().upper() if i_desc is not None and r[i_desc] else ""
        if desc.startswith("PCB"):
            continue
        parts.append(
            {
                "item": r[i_item] if i_item is not None else "",
                "refdes": r[i_ref] if i_ref is not None else "",
                "mpn": pn,
                "mfr": (r[i_mfr] if i_mfr is not None else "") or "",
            }
        )
    return parts


# --------------------------------------------------------------------------- #
# Flagging
# --------------------------------------------------------------------------- #
NONACTIVE_TOKENS = (
    "obsolete",
    "discontinu",
    "not for new",
    "not recommended",
    "nrnd",
    "end of life",
    "eol",
    "last time buy",
    "ltb",
    "not found",
    "no dk match",
    "no match",
    "unknown",
    "err",
    "api error",
)


def is_flagged(dk_status, mo_status):
    def bad(s):
        s = (s or "").lower()
        if s in ("active", "(blank)", "volume production", "new product",
                 "new at mouser", "preliminary"):
            return False
        return any(tok in s for tok in NONACTIVE_TOKENS)

    return bad(dk_status) or bad(mo_status)


# --------------------------------------------------------------------------- #
# Main
# --------------------------------------------------------------------------- #
def main():
    if len(sys.argv) < 2:
        sys.exit("Usage: bom_lifecycle_check.py path/to/bom.xlsx")
    bom_path = sys.argv[1]
    if not os.path.exists(bom_path):
        sys.exit(f"ERROR: BOM not found: {bom_path}")

    load_env()
    dk_id = require("DIGIKEY_CLIENT_ID")
    dk_secret = require("DIGIKEY_CLIENT_SECRET")
    mo_key = require("MOUSER_API_KEY")

    parts = read_bom(bom_path)
    print(f"Loaded {len(parts)} parts from {bom_path}\n")

    print("Authenticating with Digi-Key...")
    token = digikey_token(dk_id, dk_secret)
    print("OK\n")

    results = []
    for idx, p in enumerate(parts, 1):
        mpn = p["mpn"]
        dk_status, dk_match, dk_note = digikey_status(mpn, token, dk_id)
        time.sleep(DIGIKEY_DELAY)
        mo_status, mo_match, mo_avail = mouser_status(mpn, mo_key)
        time.sleep(MOUSER_DELAY)
        flag = is_flagged(dk_status, mo_status)
        # surface a renamed/reformatted canonical PN inline
        dk_extra = ""
        if dk_note in ("reformatted", "renamed?") and dk_match and dk_match != mpn:
            dk_extra = f" -> {dk_match}"
        results.append(
            {
                **p,
                "digikey_status": dk_status,
                "digikey_matched_mpn": dk_match,
                "digikey_note": dk_note,
                "mouser_status": mo_status,
                "mouser_matched_mpn": mo_match,
                "mouser_availability": mo_avail,
                "flag": "FLAG" if flag else "",
            }
        )
        mark = "  <-- FLAG" if flag else ""
        print(
            f"[{idx:2}/{len(parts)}] {mpn:<28} "
            f"DK={dk_status + dk_extra:<30} MO={mo_status:<20}{mark}"
        )

    # CSV
    out = os.path.splitext(bom_path)[0] + "_lifecycle.csv"
    cols = ["item", "refdes", "mpn", "mfr", "digikey_status",
            "digikey_matched_mpn", "digikey_note",
            "mouser_status", "mouser_matched_mpn", "mouser_availability", "flag"]
    with open(out, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=cols)
        w.writeheader()
        for r in results:
            w.writerow({k: r.get(k, "") for k in cols})

    flagged = [r for r in results if r["flag"]]
    print("\n" + "=" * 70)
    print(f"{len(flagged)} of {len(results)} parts flagged (not clearly Active):\n")
    for r in flagged:
        print(f"  {r['refdes'] or '-':<20} {r['mpn']:<28} "
              f"DK={r['digikey_status']}  MO={r['mouser_status']}")
    print(f"\nFull results written to: {out}")


if __name__ == "__main__":
    main()
