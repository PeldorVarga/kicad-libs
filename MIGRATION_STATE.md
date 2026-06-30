# Pump-controller → Personal DB migration — resume state

_Last updated: 2026-06-30 (session "symbol-conversion"). ✅ MIGRATION COMPLETE — all 41
components relinked & verified (incl. formerly-deferred #29 SW1, #33 IC8), power symbols moved
to stock power: lib, and H1/H2 mounting pads converted. The schematic now has ZERO eagle-import
references. Three DB symbol fixes + two custom PERSONAL footprints drawn this migration (see notes)._

## What this task is

Relinking the Eagle-ported KiCad project `pump_control_0-10/hardware/pump_controller_rp2040`
to use parts from the `personal-kicad-libs` SQLite database library. One DB part at a
time: Claude hands the user a component card with its affected reference designators; the
**user** performs the symbol+footprint replacement in KiCad and verifies the schematic and
board are still wired correctly (or fixes), then replies `next`.

## Key paths

- DB library repo:   `/home/ckessinger@nevco.local/Documents/personal/personal-kicad-libs`
- KiCad project:     `/home/ckessinger@nevco.local/Documents/personal/pump_control_0-10/hardware/pump_controller_rp2040`
- DB part data:      `parts.db` (gitignored) / `parts.sql` (source of truth)
- Designator map source: derived by joining DB `lcsc_pn` against the project BOMs
  `pump_controller_rp2040_bom.csv` (simple) and `pump_controller_rp2040.csv` (rich, latin-1, `;`-delimited).

## Environment notes (already solved — don't re-debug unless broken)

- KiCad 10 is **flatpak** (`org.kicad.KiCad`), runtime `org.gnome.Sdk/50`.
- Stock KiCad libs live in flatpak runtime; verified all symbols/footprints resolve there.
- **Database library ODBC fix (DONE):** flatpak shipped no SQLite ODBC driver. Staged host
  driver at `~/.config/odbc-kicad/libsqlite3odbc.so` + `odbcinst.ini`. The
  `personal-parts.kicad_dbl` connection string was changed to the **full driver path**
  (`Driver=/home/.../odbc-kicad/libsqlite3odbc.so;Database=.../parts.db;`) which is what made
  it connect. (A `flatpak override --env=ODBCSYSINI=...` was also set but full-path is what
  worked.) NOTE: connection string is now machine-specific — may revert to portable
  `Driver=SQLite3` later, but only after confirming odbcinst route works.

## HOW CLAUDE PRESENTS EACH COMPONENT (format to keep using)

For each component, Claude posts a card titled `## ▶ Component N / 41` with a table:

| field | value |
| **Designators** | the exact refdes affected (bold) |
| **Relink to** | `Personal:<internal_pn>` |
| **Symbol** | stock `lib:name` |
| **Footprint** | stock `lib:name` |
| **Value** | value + key specs + LCSC PN |

Plus any per-part caveat (e.g. collapsed BOM lines, pinout stand-ins). Then waits for the
user to reply `next` (done/verified) or describe a problem.

## KiCad dialog settings the user applies each time (Tools → Change Symbols / Update PCB)

- ✅ Re-link footprints by reference designator
- ✅ Replace footprints with those specified by the symbols
- ✅ Remove fields not in library symbol  (strips leftover Eagle attrs like RATING/TOL/MFG_PN_1)
- ❌ Delete footprints with no symbols
- "not found" noise for un-migrated parts is expected — ignore.

## PROGRESS — 41 components total

✅ DONE (verified by user): ALL 1–41. Migration complete.

1. RES-0603-1K-1      → R1 R4 R23 R24
2. RES-0603-2K1-1     → R35
3. RES-0603-4K7-1     → R11 R17 R30 R31
4. RES-0603-10K-1     → R2 R3 R5 R6 R7 R8 R9 R10 R15 R16 R21 R22
5. RES-0603-27R-1     → R32 R33
6. RES-0603-240R-1    → R25 R26 R27 R28 R29 R34
   (caveat: BOM split R34=1% / R25-29=5% but same LCSC C23350 → one part, tagged 1%)
7.  RES-1206-10R-1            → R12 R18            | Device:R_Small / Resistor_SMD:R_1206_3216Metric | 10R 5% 0.5W 1206 C137219
8.  RES-1206-22R-1            → R13 R19            | Device:R_Small / Resistor_SMD:R_1206_3216Metric | 22R 5% 0.5W 1206 C859172
9.  RES-TRIM-TC33X-10K-1      → VR1 VR2            | Device:R_Potentiometer_Trim / Potentiometer_SMD:Potentiometer_Bourns_TC33X_Vertical | 10k trimmer C719176
10. CAP-0603-100N-50V-X7R-1   → C1 C2 C3 C4 C5 C6 C7 C10 C11 C14 C15 C20 C23 C30 | Device:C_Small / Capacitor_SMD:C_0603_1608Metric | 100n 50V X7R C1591
11. CAP-0603-100N-100V-X7R-1  → C26               | Device:C_Small / Capacitor_SMD:C_0603_1608Metric | 100n 100V X7R C77058
12. CAP-0603-270P-50V-X7R-1   → C19 C22           | Device:C_Small / Capacitor_SMD:C_0603_1608Metric | 270p 50V X7R C1608
13. CAP-0603-1U-25V-X7R-1     → C8 C9 C27         | Device:C_Small / Capacitor_SMD:C_0603_1608Metric | 1u 25V X7R C29936
14. CAP-0603-2U2-10V-X7R-1    → C16 C17           | Device:C_Small / Capacitor_SMD:C_0603_1608Metric | 2u2 10V X7R C86018
15. CAP-0603-15P-50V-C0G-1    → C12 C13           | Device:C_Small / Capacitor_SMD:C_0603_1608Metric | 15p 50V C0G C1644 (BOM said 10V; datasheet=50V)
16. CAP-0805-10U-25V-X5R-1    → C18 C21           | Device:C_Small / Capacitor_SMD:C_0805_2012Metric | 10u 25V X5R C15850 (Samsung CL21A106KAYNNNE)
17. CAP-1206-10U-25V-X7R-1    → C24 C25           | Device:C_Small / Capacitor_SMD:C_1206_3216Metric | 10u 25V X7R C14860 (Samsung CL31B106KAHNNNE)
18. CAP-TH-220U-100V-ELEC-1   → C28 C29           | Device:C_Polarized_Small / Capacitor_THT:CP_Radial_D16.0mm_P7.50mm | 220u 100V radial THT (no LCSC)
19. XTL-12M-12P-1             → Y1                | Device:Crystal_GND24_Small / Crystal:Crystal_SMD_Abracon_ABM8G-4Pin_3.2x2.5mm | 12MHz 12pF 50ppm Abracon ABM8-272-T3 C20625731
20. DIO-SMA-S1B-1             → D3                | Device:D / Diode_SMD:D_SMA | rectifier 100V 1A S1B C503811
21. DIO-SMA-TVS-SMAJ12A-1     → D1 D2             | **Diode:SMAJ12A** / Diode_SMD:D_SMA | TVS unidirectional Vishay SMAJ12A-E3/61 C89613
    ⚠ DB SYMBOL CHANGED this session: was Device:D_TVS (bidirectional, wrong) → now Diode:SMAJ12A (unidirectional). See "DB changes pending commit".
22. DIO-SOD123FL-1            → D4 D5             | Device:D / Diode_SMD:D_SOD-123F | SOD-123FL C3020461
23. DIO-LED-0603-YELLOW-1     → LED1 LED2         | Device:LED / LED_SMD:LED_0603_1608Metric | Yellow Lite-On LTST-C190KSKT C125095
24. DIO-LED-0603-YELLOWGREEN-1→ LED3 LED4 LED5    | Device:LED / LED_SMD:LED_0603_1608Metric | Yellow-Green Lite-On LTST-C190KGKT C125094
25. CON-USB-MICROB-AMPH-1     → J2                | Connector:USB_B_Micro / Connector_USB:USB_Micro-B_Amphenol_10118194-0001LF_Horizontal | Amphenol 10118194-0001LF C132563
26. CON-HDR-1X2-2.54-1        → J1                | Connector_Generic:Conn_01x02 / Connector_PinHeader_2.54mm:PinHeader_1x02_P2.54mm_Vertical | C124375
27. CON-HDR-1X7-2.54-1        → X3                | Connector_Generic:Conn_01x07 / Connector_PinHeader_2.54mm:PinHeader_1x07_P2.54mm_Vertical | 7-pin 2.54 header (no LCSC)
28. CON-TB-3.5MM-1752120-1    → X1 X2             | Connector:Screw_Terminal_01x04 / TerminalBlock_Phoenix:TerminalBlock_Phoenix_PT-1,5-4-3.5-H_1x04_P3.50mm_Horizontal | Phoenix 1752120 4P 3.5mm C5443584
30. SWT-DIP-DSWB04-1          → S1                | Switch:SW_DIP_x04 / Button_Switch_THT:SW_DIP_SPSTx04_Slide_9.78x12.34mm_W7.62mm_P2.54mm | KINGTEK DSWB04LHGET C99418
31. ICP-LDO-NCP1117-3V3-1     → IC6               | Regulator_Linear:NCP1117-3.3_SOT223 / Package_TO_SOT_SMD:SOT-223-3_TabPin2 | onsemi NCP1117LPST33T3G C146799
32. ICP-LDO-LM317HV-1         → IC7               | Regulator_Linear:LM317_TO-220 / Package_TO_SOT_THT:TO-220-3_Vertical | TI LM317HV C468256
34. ICL-74HC14-SOIC14-1       → IC5               | 74xx:74HC14 / Package_SO:SOIC-14_3.9x8.7mm_P1.27mm | TI SN74HC14DR C6820
    (multi-unit: 6 gates A–F + power unit. Old flat Eagle symbol → had to hand-place units B–F + power, all ref IC5, rewire by pin#.)
35. ICL-FLASH-W25Q64-1        → IC2               | Memory_Flash:W25Q32JVSS / Package_SO:SOIC-8_5.3x5.3mm_P1.27mm | Winbond W25Q64JVSSIQ C83140 (symbol is pin-identical capacity sibling)
36. ICM-RP2040-QFN56-1        → IC1               | MCU_RaspberryPi:RP2040 / Package_DFN_QFN:QFN-56-1EP_7x7mm_P0.4mm_EP3.2x3.2mm | Raspberry Pi RP2040 C2040
37. ICA-OPAMP-TLC082-1        → IC4               | Amplifier_Operational:TL072 / Package_SO:SOIC-8_3.9x4.9mm_P1.27mm | TI TLC082/TLC072 C118202 (multi-unit: amp A, amp B, power)
38. ICA-OPTO-ACPL224-1        → IC3               | **Isolator:LTV-824** / Package_SO:SOIC-8_3.9x4.9mm_P1.27mm | Broadcom ACPL-224-500E C6795848
    ⚠ DB SYMBOL CHANGED this session: was Isolator:PC827 (DC single-LED stand-in) → now Isolator:LTV-824 (AC input, anti-parallel LED pair — user confirmed ACPL-224 is an AC opto). Same 8-pin/2-unit pinmap (u1=1,2,7,8 / u2=3,4,5,6). See "DB changes pending commit".
39. VAR-1206-VC120614-1       → R14 R20           | Device:Varistor / Resistor_SMD:R_1206_3216Metric | AVX VC120614D300DP C597753
40. VAR-1206-B72520-1         → R36               | Device:Varistor / Resistor_SMD:R_1206_3216Metric | TDK/EPCOS B72520T0400K062 C2935553
41. FUS-1206-2A-SLOW-1        → R37               | Device:Fuse / Fuse:Fuse_1206_3216Metric | one-time slow-blow (NOT PTC) Bel Fuse 0685T2000-01 C3165974

FORMERLY-DEFERRED, now DONE:
29. SWT-TACT-1825910-6-1      → SW1               | Switch:SW_Push / Button_Switch_THT:SW_PUSH_6mm | TE 1825910-6 C428628
    Resolved: hole pattern matches (6.5x4.5mm grid). Model changed 4-pin → 2-pin (SW_PUSH_6mm ties
    the two holes on each long edge: nodes 1,1 / 2,2). Board pads were net-unassigned, so no PCB
    routing lost; the two distinct switch nets land one-per-terminal.
33. ICP-BRIDGE-HDS10M-1       → IC8               | Device:D_Bridge_+A-A / PERSONAL:Bridge_HDS10M_4SMD_GullWing
    Resolved: (a) DB symbol corrected Device:D_Bridge_+-AA → Device:D_Bridge_+A-A to match board pad
    order (pad1=+, 2=AC, 3=-, 4=AC; the +-AA variant would have put "-" on an AC pad). (b) Drew
    PERSONAL.pretty/Bridge_HDS10M_4SMD_GullWing.kicad_mod as an exact replica of the board footprint
    (pads 1-4 same positions/sizes) + courtyard. (c) Created project fp-lib-table registering
    PERSONAL → ${PERSONAL_LIB}/footprints/PERSONAL.pretty. Relink was geometrically a no-op; nets
    (R_RECT / Net-(IC8-~1) / GND / C) carried over unchanged.

Mounting pads (2026-06-30): H1/H2 converted from eagle-import:MOUNT-PAD-ROUND3.6 to stock
symbol Mechanical:MountingHole_Pad + custom footprint PERSONAL:MountingHole_3.6mm_Pad (exact
replica of the board's 3.6mm-drill / 5.842mm-pad plated pad, including the via-keepout zone;
no DB part — mounting holes aren't catalog parts). Result: the schematic now has ZERO
eagle-import references; the only remaining eagle-import artifact is its still-listed entry in
the project sym-lib-table + the unused pump_controller_rp2040-eagle-import.kicad_sym file
(safe to delete for cleanup, or keep as an archive of the original import).

Power symbols (2026-06-30): +3V3 (15), GND (37), +12V (3) remapped from eagle-import to stock
`power:` lib via Change Symbols; nets preserved (pin names identical). PWR_FLAG ×3 were already stock.
Post-conversion only the 2 MOUNT-PAD symbols remain on the eagle-import lib.

Late fix (2026-06-30): C24/C25 (10u 1206, component #17) were found still on eagle-import:C-EUC1206
on page 2 — missed in the original #17 pass — and relinked to Personal:CAP-1206-10U-25V-X7R-1.
Lesson: this is a 2-page schematic; verify relink counts hit BOTH pages, not just page 1.

## DB symbol fixes made during this migration (all committed)

- diodes:    DIO-SMA-TVS-SMAJ12A-1  symbols  Device:D_TVS         → Diode:SMAJ12A         (unidirectional TVS)   [commit 6f0b507]
- ic_analog: ICA-OPTO-ACPL224-1     symbols  Isolator:PC827       → Isolator:LTV-824      (AC-input dual opto)   [commit 6f0b507]
- ic_power:  ICP-BRIDGE-HDS10M-1    symbols  Device:D_Bridge_+-AA → Device:D_Bridge_+A-A  (pad-order match)      [this commit]
- NEW footprint: footprints/PERSONAL.pretty/Bridge_HDS10M_4SMD_GullWing.kicad_mod                                [this commit]
Footprints otherwise unchanged. parts.db is gitignored; parts.sql is the committed source of truth.

## Known follow-ups / caveats

- #33 bridge custom footprint — see deferred entry above.
- #29 tactile switch THT pad match — see deferred entry above.
- Multi-unit symbols (IC5 74HC14, IC4 TL072, IC3 LTV-824): old Eagle imports were flat single
  symbols; relink yields only unit A. Remaining units must be hand-placed (same ref, next unit,
  rewire by pin number). Pin numbers are identical old↔new so net-per-pin is the ground truth.

## To verify current DB state at resume
cd personal-kicad-libs && ./scripts/rebuild_db.sh && sqlite3 parts.db "SELECT internal_pn,symbols,footprints FROM resistors;"
