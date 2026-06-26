# Claude context for personal-kicad-libs

## What this repo is

KiCad **database library** for Personal: a SQLite catalog of internal parts
(resistors, capacitors, inductors, diodes, IC-power, IC-logic, IC-analog,
connectors, RF, crystals, transistors, IC-MCU, modules, switches, fuses,
varistors) that KiCad reads via ODBC. Each row points at a stock KiCad
`library:symbol` and `library:footprint` — no duplicated geometry.

## Source of truth

`parts.sql` is canonical. `parts.db` is generated and **gitignored**. Any
change to the catalog must end with:

```
./scripts/dump_db.sh        # parts.db -> parts.sql
git add parts.sql
git commit
```

If you only edit `parts.db` and commit, your change is lost on the next pull
(because `rebuild_db.sh` will blow it away).

There are no schema migrations. `parts.sql` is a full dump — rebuilding gets
you the current schema automatically.

## File responsibilities

| File                        | Purpose                                                   |
| --------------------------- | --------------------------------------------------------- |
| `parts.sql`                 | Schema + data. Single source of truth.                    |
| `parts.db`                  | Generated SQLite DB. Never commit.                        |
| `personal-parts.kicad_dbl`     | KiCad's ODBC config. Points at `*_active` views.          |
| `scripts/rebuild_db.sh`     | `parts.sql` -> `parts.db`.                                |
| `scripts/dump_db.sh`        | `parts.db` -> `parts.sql`.                                |

## Schema conventions

- **Category-per-table.** Resistors and ICs have different attributes; one
  table per category keeps columns honest.
- Every table has: `internal_pn` (PK), `description`, `value`, `package`,
  `manufacturer`, `mpn`, `manufacturer_alt1`, `mpn_alt1`, `manufacturer_alt2`,
  `mpn_alt2`, `lcsc_pn`, `datasheet`, `status`, `symbols`, `footprints`.
- Up to 3 MPN options per row (primary + 2 alternates) for BOM resilience.
  Supplier PNs are tracked for the primary only (LCSC — Personal's sole sourcing
  channel for this catalog); alternates are discoverable from their MPN. If a
  catalog entry needs 4+ alternates, that's a signal the flat shape has
  outgrown itself — refactor to a `part_alternates` table.
- `status` is a `CHECK` constraint: `active | nonpreferred | obsolete`.
- For every `foo` table there's a `foo_active` view filtering
  `status = 'active'`. KiCad only reads the views.
- `symbols` and `footprints` hold `library:name` strings referencing stock
  KiCad libs. Typos here are the #1 failure mode — verify before committing.

## KiCad wiring

- KiCad needs `PERSONAL_LIB` set in **Preferences -> Configure Paths** pointing
  at the repo root.
- **ODBC connection string is machine-specific.** Flatpak KiCad ships no SQLite
  ODBC driver, so `Driver=SQLite3` fails (`Can't open lib 'SQLite3'`). The
  `.kicad_dbl` connection string points at a full driver path
  (`~/.config/odbc-kicad/libsqlite3odbc.so`) and an absolute `parts.db` path —
  **not** `${PERSONAL_LIB}`. See README §1. Adjust both paths per machine.
- Library format in KiCad's library manager is **Database**, path is
  `${PERSONAL_LIB}/personal-parts.kicad_dbl`.
- Changes to `parts.db` are picked up on reopen of the library — no KiCad
  restart needed.

## When making changes

### Adding a part
Run `scripts/add_part.py <category>` — an interactive form prompts field by
field. Required fields show `(required)`, optional ones `(optional)`. The
running entry is displayed above each prompt, and a final review supports
`Y`/`n`/`e<N>` to commit/cancel/edit. Auto-dumps `parts.sql` on commit
unless `--no-dump` is passed.

Categories: `resistor`, `capacitor`, `inductor`, `diode`, `ic-power`,
`ic-logic`, `ic-analog`, `varistor`. The remaining schema tables (connectors,
rf_components, crystals, transistors, ic_mcu, modules, switches, fuses) have no
`add_part.py` form yet — insert into them via raw `sqlite3` + `dump_db.sh`.

Raw `sqlite3` edits are still fine for bulk changes or status flips
(`UPDATE resistors SET status='obsolete' WHERE ...`). Always follow with
`scripts/dump_db.sh` before commit.

### Adding a field to an existing category
1. `ALTER TABLE` (or edit `parts.sql` directly — it's a dump, either works).
2. Corresponding `{ "name": ..., "column": ... }` entry in `.kicad_dbl`.
3. Rebuild + verify in KiCad.

### Adding a new category
1. `CREATE TABLE foo (...)` + `CREATE VIEW foo_active ...` in `parts.sql`.
2. New `libraries[]` entry in `.kicad_dbl` pointing at `foo_active`.
3. Match the common-column layout the other tables use — designers expect
   consistent field names across categories.

### Custom symbols / footprints
v1 is **purely stock references**. If a part genuinely can't use stock
geometry, add it under `symbols/PERSONAL.kicad_sym` or
`footprints/PERSONAL.pretty/` and reference it as `PERSONAL:<name>`. Register
these in KiCad's sym-lib-table / fp-lib-table, scoped by `PERSONAL_LIB`.

## Related context

- `../../kicad-database-library-setup.md` — design rationale for this setup.
  Read it before making architectural changes.
