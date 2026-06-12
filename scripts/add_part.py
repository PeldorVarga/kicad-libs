#!/usr/bin/env python3
"""Interactive component entry for parts.db.

Usage:
    scripts/add_part.py {resistor,capacitor,inductor,diode,ic-power,ic-logic} [--no-dump]

Prompts for each field one at a time. Required fields are tagged (required),
optional ones (optional). As you answer, the running form is displayed above
the next prompt so you can see everything entered so far. After the last
field, a review lets you commit, cancel, or edit any field by its number.
"""

import argparse
import sqlite3
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
DB = REPO_ROOT / "parts.db"
DUMP_SCRIPT = REPO_ROOT / "scripts" / "dump_db.sh"
STATUSES = ("active", "nonpreferred", "obsolete")

# Field spec: (column, label, required, ftype)
#   ftype in {"str", "int", "status", "ref"}
COMMON_HEAD = [
    ("internal_pn", "Internal PN",  True, "str"),
    ("description", "Description",  True, "str"),
]

COMMON_TAIL = [
    ("package",           "Package",              False, "str"),
    ("manufacturer",      "Manufacturer",         False, "str"),
    ("mpn",               "MPN",                  False, "str"),
    ("manufacturer_alt1", "Mfr Alt 1",            False, "str"),
    ("mpn_alt1",          "MPN Alt 1",            False, "str"),
    ("manufacturer_alt2", "Mfr Alt 2",            False, "str"),
    ("mpn_alt2",          "MPN Alt 2",            False, "str"),
    ("lcsc_pn",           "LCSC PN",              False, "str"),
    ("datasheet",         "Datasheet URL",        False, "str"),
    ("status",            "Status",               False, "status"),
    ("symbols",           "Symbol (lib:name)",    True,  "ref"),
    ("footprints",        "Footprint (lib:name)", True,  "ref"),
]

CATEGORIES = {
    "resistor": {
        "table": "resistors",
        "fields": COMMON_HEAD + [
            ("value",     "Value (e.g. 10k)", True,  "str"),
            ("tolerance", "Tolerance",        False, "str"),
            ("power",     "Power",            False, "str"),
        ] + COMMON_TAIL,
    },
    "capacitor": {
        "table": "capacitors",
        "fields": COMMON_HEAD + [
            ("value",      "Value (e.g. 100nF)",          True,  "str"),
            ("voltage",    "Voltage",                     False, "str"),
            ("tolerance",  "Tolerance",                   False, "str"),
            ("dielectric", "Dielectric (X7R, C0G, ...)",  False, "str"),
        ] + COMMON_TAIL,
    },
    "inductor": {
        "table": "inductors",
        "fields": COMMON_HEAD + [
            ("value",     "Value (e.g. 10uH)", True,  "str"),
            ("current",   "Rated current",     False, "str"),
            ("tolerance", "Tolerance",         False, "str"),
            ("dcr",       "DCR",               False, "str"),
        ] + COMMON_TAIL,
    },
    "diode": {
        "table": "diodes",
        "fields": COMMON_HEAD + [
            ("value",    "Value (MPN-ish label)",        False, "str"),
            ("type",     "Type (schottky, zener, ...)",  False, "str"),
            ("vf",       "Vf",                           False, "str"),
            ("if_rated", "If (forward current)",         False, "str"),
            ("vr",       "Vr",                           False, "str"),
        ] + COMMON_TAIL,
    },
    "ic-power": {
        "table": "ic_power",
        "fields": COMMON_HEAD + [
            ("value",    "Value (MPN-ish label)",          True,  "str"),
            ("function", "Function (ldo, switcher, ref)",  False, "str"),
            ("vin",      "Vin",                            False, "str"),
            ("vout",     "Vout",                           False, "str"),
            ("iout",     "Iout",                           False, "str"),
        ] + COMMON_TAIL,
    },
    "ic-logic": {
        "table": "ic_logic",
        "fields": COMMON_HEAD + [
            ("value",     "Value (MPN-ish label)",           True,  "str"),
            ("family",    "Family (74HC, 74LVC, ...)",       False, "str"),
            ("function",  "Function (inverter, NAND, ...)",  False, "str"),
            ("voltage",   "Voltage range",                   False, "str"),
            ("pin_count", "Pin count",                       False, "int"),
        ] + COMMON_TAIL,
    },
    "ic-analog": {
        "table": "ic_analog",
        "fields": COMMON_HEAD + [
            ("value",     "Value (MPN-ish label)",                True,  "str"),
            ("function",  "Function (opamp, comparator, opto)",   False, "str"),
            ("channels",  "Channels (e.g. 2)",                    False, "str"),
            ("voltage",   "Supply / isolation voltage",           False, "str"),
            ("bandwidth", "Bandwidth (GBW, data rate)",           False, "str"),
            ("pin_count", "Pin count",                            False, "int"),
        ] + COMMON_TAIL,
    },
    "varistor": {
        "table": "varistors",
        "fields": COMMON_HEAD + [
            ("value",        "Value (varistor voltage, e.g. 30V)", True,  "str"),
            ("v_working_dc", "Working voltage (DC)",               False, "str"),
            ("v_clamp",      "Clamping voltage",                   False, "str"),
            ("energy",       "Energy rating (J)",                  False, "str"),
            ("i_peak",       "Peak surge current",                 False, "str"),
        ] + COMMON_TAIL,
    },
}

RULE = "─" * 64


def clear_screen():
    # ANSI home + clear. No-op for non-TTY (piped/scripted runs).
    if sys.stdout.isatty():
        print("\033[H\033[2J", end="")
    else:
        print("\n" + RULE)


def render_form(category, fields, values):
    clear_screen()
    print(f"Adding a {category} to the catalog")
    print(RULE)
    for i, (col, label, req, _) in enumerate(fields, 1):
        if col in values:
            v = values[col]
            shown = "—" if v in (None, "") else str(v)
        else:
            shown = ""
        print(f"  [{i:2d}] {label:32s} {shown}")
    print(RULE)


def prompt(col, label, required, ftype):
    tag = "(required)" if required else "(optional)"
    while True:
        hint = ""
        if ftype == "status":
            hint = f"  [{'/'.join(STATUSES)}, default=active]"
        elif ftype == "ref":
            hint = "  (format library:name)"
        elif ftype == "int":
            hint = "  (integer)"
        raw = input(f"\n  {label} {tag}{hint}: ").strip()
        if not raw:
            if required:
                print("  → required; please enter a value")
                continue
            return "active" if ftype == "status" else None
        if ftype == "ref":
            if raw.count(":") != 1 or raw.startswith(":") or raw.endswith(":"):
                print("  → expected library:name (e.g. Device:R_Small)")
                continue
        elif ftype == "int":
            try:
                return int(raw)
            except ValueError:
                print("  → not a valid integer")
                continue
        elif ftype == "status":
            if raw not in STATUSES:
                print(f"  → must be one of {', '.join(STATUSES)}")
                continue
        return raw


def interactive_add(category, no_dump):
    spec = CATEGORIES[category]
    fields = spec["fields"]
    values = {}

    for col, label, req, ftype in fields:
        render_form(category, fields, values)
        values[col] = prompt(col, label, req, ftype)

    while True:
        render_form(category, fields, values)
        choice = input("\nCommit? [Y]es / [n]o / e<num> to edit a field: ").strip()
        if not choice or choice.lower() == "y":
            break
        if choice.lower() == "n":
            print("aborted — no changes made")
            return
        if choice.lower().startswith("e"):
            rest = choice[1:].strip()
            try:
                n = int(rest)
                if not 1 <= n <= len(fields):
                    raise ValueError
            except ValueError:
                input(f"  → enter e<N> where N is 1..{len(fields)} (press Enter)")
                continue
            col, label, req, ftype = fields[n - 1]
            render_form(category, fields, values)
            values[col] = prompt(col, label, req, ftype)
            continue
        input(f"  → unknown choice {choice!r} (press Enter)")

    if not DB.exists():
        sys.exit(f"error: {DB} not found — run scripts/rebuild_db.sh first")

    cols = [c for c, *_ in fields]
    vals = [values[c] for c in cols]
    placeholders = ", ".join("?" * len(cols))
    sql = f"INSERT INTO {spec['table']} ({', '.join(cols)}) VALUES ({placeholders})"
    try:
        with sqlite3.connect(DB) as con:
            con.execute(sql, vals)
    except sqlite3.IntegrityError as e:
        sys.exit(f"error: {e}")

    print(f"\nadded {values['internal_pn']} to {spec['table']}")
    if no_dump:
        print("note: --no-dump set; run scripts/dump_db.sh before commit")
        return
    try:
        subprocess.run([str(DUMP_SCRIPT)], check=True)
    except (subprocess.CalledProcessError, FileNotFoundError) as e:
        print(f"warning: auto-dump failed ({e}); run scripts/dump_db.sh manually",
              file=sys.stderr)


def main():
    parser = argparse.ArgumentParser(
        prog="add_part.py",
        description="Interactive entry for the Personal parts catalog.",
    )
    parser.add_argument("category", choices=list(CATEGORIES))
    parser.add_argument("--no-dump", action="store_true",
                        help="skip auto-dump to parts.sql after insert")
    args = parser.parse_args()
    try:
        interactive_add(args.category, args.no_dump)
    except (KeyboardInterrupt, EOFError):
        print("\naborted")
        sys.exit(130)


if __name__ == "__main__":
    main()
