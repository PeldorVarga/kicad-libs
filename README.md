# Personal KiCad Parts Library

Internal parts catalog for KiCad, backed by SQLite and surfaced to KiCad via
ODBC as a **database library**. Stock KiCad symbol/footprint libraries are
referenced directly — nothing is duplicated.

## First-time setup

### 1. Install the ODBC driver

```bash
sudo apt install unixodbc libsqliteodbc sqlite3
```

On a **native** (non-flatpak) KiCad, verify `/etc/odbcinst.ini` has a `[SQLite3]`
section; the `.kicad_dbl` can then use the portable `Driver=SQLite3` alias.

**Flatpak KiCad** (`org.kicad.KiCad`) ships **no** SQLite ODBC driver and can't
resolve the `Driver=SQLite3` alias — it fails with
`could not connect to database … Can't open lib 'SQLite3' : file not found`.
Stage the host driver where the sandbox can reach it:

```bash
mkdir -p ~/.config/odbc-kicad
cp "$(dpkg -L libsqliteodbc | grep -m1 '/libsqlite3odbc.*\.so')" ~/.config/odbc-kicad/
```

and point the `.kicad_dbl` `connection_string` straight at the `.so` by full
path instead of the alias (this is how this repo's `.kicad_dbl` is configured):

```
Driver=/home/<you>/.config/odbc-kicad/libsqlite3odbc.so;Database=/abs/path/to/parts.db;
```

⚠️ The full-path form makes the connection string **machine-specific** (absolute
driver + `parts.db` paths). Adjust both paths when cloning to a new machine.

### 2. Clone and build the database

```bash
git clone <this repo> personal-kicad-libs
cd personal-kicad-libs
./scripts/rebuild_db.sh
```

### 3. Point KiCad at the repo

In KiCad: **Preferences -> Configure Paths** -> add

| Name        | Path                              |
| ----------- | --------------------------------- |
| `PERSONAL_LIB` | absolute path to this repo's root |

Then **Preferences -> Manage Symbol Libraries** -> **Global Libraries** -> **Add**:

| Field    | Value                      |
| -------- | -------------------------- |
| Nickname | `Personal`                    |
| Format   | `Database`                 |
| Path     | `${PERSONAL_LIB}/personal-parts.kicad_dbl` |

Press `A` in a schematic. `Personal` should appear with its categories:
Resistors, Capacitors, Inductors, Diodes, IC - Power, IC - Logic, IC - Analog,
Connectors, RF Components, Crystals, Transistors, IC - MCU, Modules, Switches,
Fuses, Varistors.

## Everyday workflow

### Pulling changes from others

```bash
git pull
./scripts/rebuild_db.sh
```

Reopen the library in KiCad (or reopen the schematic) to pick up new rows.

### Adding a part (preferred: `add_part.py`)

```bash
./scripts/add_part.py resistor
```

The script runs an interactive form, prompting for each field one at a time.
Required fields are tagged `(required)`, optional ones `(optional)`. The
running entry is displayed above each prompt so you can see everything
you've entered as you go. After the last field, a review lets you commit
(`Y`), cancel (`n`), or edit any field by its number (`e3` edits the third
field). On commit, the script INSERTs into `parts.db` and auto-runs
`dump_db.sh`.

Categories: `resistor`, `capacitor`, `inductor`, `diode`, `ic-power`,
`ic-logic`, `ic-analog`, `varistor`. Each has its own field list — the
resistor form asks for `tolerance`/`power`, the capacitor form asks for
`voltage`/`dielectric`, etc. (Other tables in the schema — connectors, RF,
crystals, transistors, IC-MCU, modules, switches, fuses — are populated via
raw `sqlite3` inserts until an `add_part.py` form is added for them.)

Pass `--no-dump` to defer the `parts.sql` dump (useful when adding several
parts in a row); run `./scripts/dump_db.sh` once at the end.

```bash
git add parts.sql && git commit -m "Add RES-0603-4K7-1" && git push
```

### Editing or bulk updates

For edits, status changes, or anything not a single-row insert:

```bash
sqlite3 parts.db
> UPDATE resistors SET status='obsolete' WHERE internal_pn = 'RES-0603-10K-1';
> .quit

./scripts/dump_db.sh
git add parts.sql && git commit && git push
```

**Always `dump_db.sh` before committing.** `parts.db` is `.gitignore`d —
`parts.sql` is the source of truth.

### Adding a new category (e.g. connectors)

1. Add `CREATE TABLE connectors (...)` and `CREATE VIEW connectors_active ...`
   to `parts.sql`.
2. Add a corresponding `libraries` entry in `personal-parts.kicad_dbl`.
3. `./scripts/rebuild_db.sh` and verify in KiCad.

### Deprecating a part

```sql
UPDATE resistors SET status = 'obsolete' WHERE internal_pn = '...';
```

Obsolete rows stay in the base table (audit trail) but are filtered out of the
`*_active` views, so they disappear from KiCad's chooser.

## BOM lifecycle checker (`tools/bom_lifecycle_check.py`)

Checks every line of a board BOM against **Digi-Key** and **Mouser** and flags
any part that isn't clearly Active — obsolete, NRND / not-for-new-designs,
last-time-buy, end-of-life, or simply not carried. Use it to catch EOL exposure
before it bites a build.

It reads each distributor's authoritative lifecycle field directly via API:

- Digi-Key — Product Information V4 → `Product.ProductStatus.Status`
- Mouser — Search API v1 → `Parts[].LifecycleStatus`

### One-time setup

1. **Dependency** (the only non-stdlib one):

   ```bash
   python3 -m pip install --user openpyxl
   ```

2. **API keys** — both are free:
   - Digi-Key: register an app at <https://developer.digikey.com>, **Production**
     (not Sandbox), subscribed to **Product Information V4**. You get a
     **Client ID + Client Secret** (OAuth client-credentials).
   - Mouser: request a **Search API** key at <https://www.mouser.com/api-hub/>
     (note: a Search-API key, *not* an Order-API key — the latter is rejected
     with `Invalid unique identifier`).

3. **Store them** in `~/.config/parts-api.env` (read automatically; never
   commit this file):

   ```bash
   cat > ~/.config/parts-api.env <<'EOF'
   DIGIKEY_CLIENT_ID=...
   DIGIKEY_CLIENT_SECRET=...
   MOUSER_API_KEY=...
   EOF
   chmod 600 ~/.config/parts-api.env
   ```

   Already-exported environment variables of the same names take precedence.

### Usage

```bash
tools/bom_lifecycle_check.py path/to/bom.xlsx
```

The BOM must be `.xlsx`. Convert a legacy `.xls` first:

```bash
libreoffice --headless --convert-to xlsx "048-0408RG.xls" --outdir /tmp
tools/bom_lifecycle_check.py "/tmp/048-0408RG.xlsx"
```

Expected columns (the header row is auto-detected, so leading title rows are
fine): `ITEM`, `REF DES`, `DESCRIPTION`, `MANUFACTURER`, and an MPN column named
either `MPN` or `PART NO.`. Bare-PCB / house part numbers (e.g. `029-0495`,
`A29-0494`) are skipped automatically.

### Output

- A status table on stdout, one row per part, flagging non-active lines.
- A CSV next to the BOM: `<bom>_lifecycle.csv`, with the matched distributor
  MPNs and Mouser availability for the record.

### Notes

- **MPN normalization.** A BOM MPN that doesn't match exactly (Panasonic
  `ERJ3EKF1000V` vs Digi-Key's `ERJ-3EKF1000V`, Molex `22288072` vs
  `0022288072`, or a manufacturer rename like Johanson `2450AT18D0100E` →
  `2450AT18D0100001E`) is resolved via a keyword fallback and reported with a
  `-> canonical-PN` annotation so you can update the BOM. Renames flagged
  `renamed?` are best-guess matches — verify spec/footprint before editing.
- **Mouser lifecycle is sparse.** Mouser leaves `LifecycleStatus` blank for most
  in-production parts, so a blank is treated as "not a red flag." A part Mouser
  doesn't list is reported as not-stocked (verify a second source), not as EOL.

## Layout

```
personal-kicad-libs/
├── CLAUDE.md                 Context for Claude Code sessions in this repo
├── README.md
├── .gitignore
├── parts.sql                 SCHEMA + DATA (source of truth, commit this)
├── parts.db                  Generated from parts.sql (gitignored)
├── personal-parts.kicad_dbl     KiCad library config
├── scripts/
│   ├── rebuild_db.sh         parts.sql -> parts.db
│   └── dump_db.sh            parts.db  -> parts.sql
└── tools/
    └── bom_lifecycle_check.py  Digi-Key + Mouser BOM EOL checker
```

Custom symbol / footprint libraries (`PERSONAL.kicad_sym`, `PERSONAL.pretty/`)
will be added under `symbols/` and `footprints/` if/when a part can't use
stock KiCad geometry. v1 is purely stock-symbol references.

## Design notes

- **Schema migrations aren't a thing.** `parts.sql` is a full dump of schema +
  data. Pull it, rebuild, you're current. No `ALTER TABLE` bookkeeping.
- **Views enforce status filtering.** `.kicad_dbl` reads from `*_active` views,
  never the raw tables — obsolete parts stay archived without polluting the
  chooser.
- **SQLite is not a lock-in.** Migrating to PostgreSQL later changes only
  `connection_string` in `.kicad_dbl`.

For deeper rationale see `../../kicad-database-library-setup.md`.
