-- Personal KiCad parts database
-- Source of truth for schema + data. parts.db is regenerated from this file.
-- Rebuild:  ./scripts/rebuild_db.sh
-- Dump:     ./scripts/dump_db.sh
PRAGMA foreign_keys=OFF;
BEGIN TRANSACTION;
CREATE TABLE resistors (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    tolerance          TEXT,
    power              TEXT,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO resistors VALUES('RES-0603-1K-1','1 kOhm 1% 0.1W 0603 thick film','1k','1%','0.1W','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C21190',NULL,'active','Device:R_Small','Resistor_SMD:R_0603_1608Metric');
INSERT INTO resistors VALUES('RES-0603-2K1-1','2.1 kOhm 1% 0.1W 0603 thick film','2.1k','1%','0.1W','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C22902',NULL,'active','Device:R_Small','Resistor_SMD:R_0603_1608Metric');
INSERT INTO resistors VALUES('RES-0603-4K7-1','4.7 kOhm 5% 0.1W 0603 thick film','4.7k','5%','0.1W','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C23162',NULL,'active','Device:R_Small','Resistor_SMD:R_0603_1608Metric');
INSERT INTO resistors VALUES('RES-0603-10K-1','10 kOhm 5% 0.1W 0603 thick film','10k','5%','0.1W','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C15401',NULL,'active','Device:R_Small','Resistor_SMD:R_0603_1608Metric');
INSERT INTO resistors VALUES('RES-0603-27R-1','27 Ohm 5% 0.1W 0603 thick film','27R','5%','0.1W','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C25190',NULL,'active','Device:R_Small','Resistor_SMD:R_0603_1608Metric');
INSERT INTO resistors VALUES('RES-0603-240R-1','240 Ohm 1% 0.1W 0603 thick film','240R','1%','0.1W','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C23350',NULL,'active','Device:R_Small','Resistor_SMD:R_0603_1608Metric');
INSERT INTO resistors VALUES('RES-1206-10R-1','10 Ohm 5% 0.5W 1206 thick film','10R','5%','0.5W','1206',NULL,NULL,NULL,NULL,NULL,NULL,'C137219',NULL,'active','Device:R_Small','Resistor_SMD:R_1206_3216Metric');
INSERT INTO resistors VALUES('RES-1206-22R-1','22 Ohm 5% 0.5W 1206 thick film','22R','5%','0.5W','1206',NULL,NULL,NULL,NULL,NULL,NULL,'C859172',NULL,'active','Device:R_Small','Resistor_SMD:R_1206_3216Metric');
INSERT INTO resistors VALUES('RES-TRIM-TC33X-10K-1','Trimmer potentiometer 10k 25% 0.1W SMD top-adjust (Bourns TC33X)','10k','25%','0.1W','TC33X 3mm SMD','BOURNS','TC33X-2-103E',NULL,NULL,NULL,NULL,'C719176',NULL,'active','Device:R_Potentiometer_Trim','Potentiometer_SMD:Potentiometer_Bourns_TC33X_Vertical');
CREATE TABLE capacitors (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    voltage            TEXT,
    tolerance          TEXT,
    dielectric         TEXT,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO capacitors VALUES('CAP-0603-100N-50V-X7R-1','100 nF 50V X7R 0603 MLCC','100nF','50V',NULL,'X7R','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C1591',NULL,'active','Device:C_Small','Capacitor_SMD:C_0603_1608Metric');
INSERT INTO capacitors VALUES('CAP-0603-100N-100V-X7R-1','100 nF 100V X7R 0603 MLCC','100nF','100V',NULL,'X7R','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C77058',NULL,'active','Device:C_Small','Capacitor_SMD:C_0603_1608Metric');
INSERT INTO capacitors VALUES('CAP-0603-270P-50V-X7R-1','270 pF 50V X7R 0603 MLCC','270pF','50V',NULL,'X7R','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C1608',NULL,'active','Device:C_Small','Capacitor_SMD:C_0603_1608Metric');
INSERT INTO capacitors VALUES('CAP-0603-1U-25V-X7R-1','1 uF 25V X7R 0603 MLCC','1uF','25V',NULL,'X7R','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C29936',NULL,'active','Device:C_Small','Capacitor_SMD:C_0603_1608Metric');
INSERT INTO capacitors VALUES('CAP-0603-2U2-10V-X7R-1','2.2 uF 10V X7R 0603 MLCC','2.2uF','10V',NULL,'X7R','0603',NULL,NULL,NULL,NULL,NULL,NULL,'C86018',NULL,'active','Device:C_Small','Capacitor_SMD:C_0603_1608Metric');
INSERT INTO capacitors VALUES('CAP-0603-15P-50V-C0G-1','15 pF 50V C0G 0603 MLCC','15pF','50V','5%','C0G','0603','Samsung','CL10C150JB8NNNC',NULL,NULL,NULL,NULL,'C1644',NULL,'active','Device:C_Small','Capacitor_SMD:C_0603_1608Metric');
INSERT INTO capacitors VALUES('CAP-0805-10U-25V-X5R-1','10 uF 25V X5R 0805 MLCC','10uF','25V','10%','X5R','0805','Samsung','CL21A106KAYNNNE',NULL,NULL,NULL,NULL,'C15850',NULL,'active','Device:C_Small','Capacitor_SMD:C_0805_2012Metric');
INSERT INTO capacitors VALUES('CAP-1206-10U-25V-X7R-1','10 uF 25V X7R 1206 MLCC','10uF','25V','10%','X7R','1206','Samsung','CL31B106KAHNNNE',NULL,NULL,NULL,NULL,'C14860',NULL,'active','Device:C_Small','Capacitor_SMD:C_1206_3216Metric');
INSERT INTO capacitors VALUES('CAP-TH-220U-100V-ELEC-1','220 uF 100V aluminum electrolytic radial THT (D16 P7.5mm)','220uF','100V',NULL,'aluminum','Radial D16 P7.5mm',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'active','Device:C_Polarized_Small','Capacitor_THT:CP_Radial_D16.0mm_P7.50mm');
CREATE TABLE inductors (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    current            TEXT,
    tolerance          TEXT,
    dcr                TEXT,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
CREATE TABLE diodes (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT,
    type               TEXT,
    vf                 TEXT,
    if_rated           TEXT,
    vr                 TEXT,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO diodes VALUES('DIO-SMA-S1B-1','Rectifier diode 100V 1A SMA (DO-214AC)','S1B','rectifier',NULL,'1A','100V','DO-214AC (SMA)',NULL,'S1B',NULL,NULL,NULL,NULL,'C503811',NULL,'active','Device:D','Diode_SMD:D_SMA');
INSERT INTO diodes VALUES('DIO-SMA-TVS-SMAJ12A-1','TVS diode unidirectional 12V standoff, 13.3V Vbr, 19.9V clamp, 400W SMA (DO-214AC)','SMAJ12A','tvs',NULL,NULL,'12V','DO-214AC (SMA)','Vishay','SMAJ12A-E3/61',NULL,NULL,NULL,NULL,'C89613',NULL,'active','Diode:SMAJ12A','Diode_SMD:D_SMA');
INSERT INTO diodes VALUES('DIO-SOD123FL-1','Diode SOD-123FL','D-SOD123FL',NULL,NULL,NULL,NULL,'SOD-123FL',NULL,NULL,NULL,NULL,NULL,NULL,'C3020461',NULL,'active','Device:D','Diode_SMD:D_SOD-123F');
INSERT INTO diodes VALUES('DIO-LED-0603-YELLOW-1','LED Yellow 0603 SMD (Lite-On LTST-C190KSKT)','Yellow','led','2.1V',NULL,NULL,'0603','Lite-On','LTST-C190KSKT',NULL,NULL,NULL,NULL,'C125095',NULL,'active','Device:LED','LED_SMD:LED_0603_1608Metric');
INSERT INTO diodes VALUES('DIO-LED-0603-YELLOWGREEN-1','LED Yellow-Green 0603 SMD (Lite-On LTST-C190KGKT)','Yellow-Green','led','2.0V',NULL,NULL,'0603','Lite-On','LTST-C190KGKT',NULL,NULL,NULL,NULL,'C125094',NULL,'active','Device:LED','LED_SMD:LED_0603_1608Metric');
CREATE TABLE ic_power (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    function           TEXT,
    vin                TEXT,
    vout               TEXT,
    iout               TEXT,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO ic_power VALUES('ICP-LDO-NCP1117-3V3-1','LDO regulator 3.3V 1A SOT-223 (onsemi NCP1117)','NCP1117-3.3','ldo',NULL,'3.3V','1A','SOT-223','onsemi','NCP1117LPST33T3G',NULL,NULL,NULL,NULL,'C146799',NULL,'active','Regulator_Linear:NCP1117-3.3_SOT223','Package_TO_SOT_SMD:SOT-223-3_TabPin2');
INSERT INTO ic_power VALUES('ICP-LDO-LM317HV-1','Adjustable LDO regulator 1.2-57V 1.5A TO-220 (TI LM317HV)','LM317HV','ldo','up to 60V','1.2-57V adj','1.5A','TO-220','Texas Instruments','LM317HV',NULL,NULL,NULL,NULL,'C468256',NULL,'active','Regulator_Linear:LM317_TO-220','Package_TO_SOT_THT:TO-220-3_Vertical');
INSERT INTO ic_power VALUES('ICP-BRIDGE-HDS10M-1','Bridge rectifier 1000V 1A SMD (Diodes Inc HDS10M-13)','HDS10M','bridge rectifier','1000V',NULL,'1A','HD SMD','Diodes Inc','HDS10M-13',NULL,NULL,NULL,NULL,'C2987006',NULL,'active','Device:D_Bridge_+-AA','PERSONAL:Bridge_HDS10M_4SMD_GullWing');
CREATE TABLE ic_logic (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    family             TEXT,
    function           TEXT,
    voltage            TEXT,
    pin_count          INTEGER,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO ic_logic VALUES('ICL-74HC14-SOIC14-1','Hex Schmitt-trigger inverter 74HC14 SOIC-14 (TI SN74HC14DR)','SN74HC14','74HC','hex inverter (Schmitt)','2-6V',14,'SOIC-14','Texas Instruments','SN74HC14DR',NULL,NULL,NULL,NULL,'C6820',NULL,'active','74xx:74HC14','Package_SO:SOIC-14_3.9x8.7mm_P1.27mm');
INSERT INTO ic_logic VALUES('ICL-FLASH-W25Q64-1','64 Mbit SPI NOR flash 133MHz SOIC-8 208mil (Winbond W25Q64JV)','W25Q64','SPI NOR','64 Mbit flash memory','2.7-3.6V',8,'SOIC-8 208mil','Winbond','W25Q64JVSSIQ',NULL,NULL,NULL,NULL,'C83140',NULL,'active','Memory_Flash:W25Q32JVSS','Package_SO:SOIC-8_5.3x5.3mm_P1.27mm');
CREATE TABLE connectors (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    type               TEXT,             -- 'rf' | 'header' | 'usb' | 'battery' | ...
    pin_count          INTEGER,
    pitch              TEXT,
    gender             TEXT,             -- 'male' | 'female' | 'jack' | 'plug' | ...
    orientation        TEXT,             -- 'straight' | 'right_angle' | ...
    mounting           TEXT,             -- 'th' | 'smd'
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO connectors VALUES('CON-USB-MICROB-AMPH-1','USB 2.0 Micro-B receptacle SMD (Amphenol 10118194-0001LF)','USB-MicroB','usb',5,NULL,'female','right_angle','smd','Micro-B receptacle','Amphenol ICC','10118194-0001LF',NULL,NULL,NULL,NULL,'C132563',NULL,'active','Connector:USB_B_Micro','Connector_USB:USB_Micro-B_Amphenol_10118194-0001LF_Horizontal');
INSERT INTO connectors VALUES('CON-HDR-1X2-2.54-1','Pin header 1x2 2.54mm vertical THT (B-2100S02P-A110)','HDR-1X2','header',2,'2.54mm','male','vertical','th','1x2 2.54mm','Ckmtw','B-2100S02P-A110',NULL,NULL,NULL,NULL,'C124375',NULL,'active','Connector_Generic:Conn_01x02','Connector_PinHeader_2.54mm:PinHeader_1x02_P2.54mm_Vertical');
INSERT INTO connectors VALUES('CON-HDR-1X7-2.54-1','Pin header 1x7 2.54mm vertical THT','HDR-1X7','header',7,'2.54mm','male','vertical','th','1x7 2.54mm',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'active','Connector_Generic:Conn_01x07','Connector_PinHeader_2.54mm:PinHeader_1x07_P2.54mm_Vertical');
INSERT INTO connectors VALUES('CON-TB-3.5MM-1752120-1','Terminal block 4-pole 3.5mm 300V 10A THT horizontal (Phoenix Contact 1752120)','TB-4P','terminal_block',4,'3.5mm','female','right_angle','th','4-pos 3.5mm','Phoenix Contact','1752120',NULL,NULL,NULL,NULL,'C5443584',NULL,'active','Connector:Screw_Terminal_01x04','TerminalBlock_Phoenix:TerminalBlock_Phoenix_PT-1,5-4-3.5-H_1x04_P3.50mm_Horizontal');
CREATE TABLE rf_components (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    function           TEXT,             -- 'antenna' | 'filter' | 'balun' | 'match' | ...
    freq_range         TEXT,
    impedance          TEXT,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
CREATE TABLE crystals (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,    -- frequency, e.g., '32.768kHz'
    load_capacitance   TEXT,
    tolerance          TEXT,             -- e.g., '20ppm'
    esr                TEXT,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO crystals VALUES('XTL-12M-12P-1','Crystal 12.000 MHz 12pF 50ppm 100 Ohm ESR 4-pad SMD 3.2x2.5mm','12MHz','12pF','50ppm','100 Ohm','3.2x2.5mm 4-pad SMD','Abracon','ABM8-272-T3',NULL,NULL,NULL,NULL,'C20625731',NULL,'active','Device:Crystal_GND24_Small','Crystal:Crystal_SMD_Abracon_ABM8G-4Pin_3.2x2.5mm');
CREATE TABLE transistors (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    type               TEXT,             -- 'nmos' | 'pmos' | 'npn' | 'pnp'
    v_max              TEXT,             -- generic max V (Vds for FET, Vce for BJT)
    i_max              TEXT,             -- generic max I (Id for FET, Ic for BJT)
    rds_on             TEXT,             -- MOSFET only; NULL for BJT
    vgs_th             TEXT,             -- MOSFET only; NULL for BJT
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
CREATE TABLE ic_mcu (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    core               TEXT,
    flash              TEXT,
    ram                TEXT,
    radio              TEXT,             -- 'none' | 'ble' | '802.15.4' | 'lora' | combos
    voltage            TEXT,
    pin_count          INTEGER,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO ic_mcu VALUES('ICM-RP2040-QFN56-1','RP2040 dual Cortex-M0+ MCU, 264KB SRAM, external flash, QFN-56 7x7mm','RP2040','dual Cortex-M0+','none (external SPI)','264KB','none','1.8-3.3V',56,'QFN-56 7x7mm','Raspberry Pi','RP2040',NULL,NULL,NULL,NULL,'C2040',NULL,'active','MCU_RaspberryPi:RP2040','Package_DFN_QFN:QFN-56-1EP_7x7mm_P0.4mm_EP3.2x3.2mm');
CREATE TABLE modules (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    function           TEXT,             -- 'wireless' | 'display' | 'imu' | ...
    interface          TEXT,
    voltage            TEXT,
    mounting           TEXT,             -- 'th' | 'smd'
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
CREATE TABLE switches (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    type               TEXT,             -- 'tactile' | 'slide' | 'rocker' | 'dip'
    contact_form       TEXT,             -- 'SPST-NO' | 'SPDT' | ...
    action             TEXT,             -- 'momentary' | 'latching'
    actuation_force    TEXT,             -- e.g., '160gf'
    current_rating     TEXT,             -- e.g., '50mA'
    voltage_rating     TEXT,             -- e.g., '12V'
    orientation        TEXT,             -- 'vertical' | 'right_angle' | 'side'
    mounting           TEXT,             -- 'th' | 'smd'
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO switches VALUES('SWT-TACT-1825910-6-1','Tactile switch SPST-NO momentary THT round button (TE 1825910-6)','TACT-SPST','tactile','SPST-NO','momentary',NULL,'50mA','24VDC','vertical','th','THT round button','TE Connectivity','1825910-6',NULL,NULL,NULL,NULL,'C428628',NULL,'active','Switch:SW_Push','Button_Switch_THT:SW_PUSH_6mm');
INSERT INTO switches VALUES('SWT-DIP-DSWB04-1','DIP switch SPST 4-position THT (KINGTEK DSWB04LHGET)','DIP-4','dip','SPST',NULL,NULL,NULL,NULL,NULL,'th','4-pos DIP','DongGuan KINGTEK','DSWB04LHGET',NULL,NULL,NULL,NULL,'C99418',NULL,'active','Switch:SW_DIP_x04','Button_Switch_THT:SW_DIP_SPSTx04_Slide_9.78x12.34mm_W7.62mm_P2.54mm');
CREATE TABLE fuses (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    type               TEXT,             -- 'fast' | 'slow' | 'ptc'
    current_rating     TEXT,             -- fast: rated current; PTC: hold current
    trip_current       TEXT,             -- PTC only; NULL for non-resettable
    voltage_rating     TEXT,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO fuses VALUES('FUS-1206-2A-SLOW-1','Fuse 2A slow-blow (time-lag) 63V 1206 SMD (Bel Fuse 0685T2000-01)','2A','slow','2A',NULL,'63V','1206','Bel Fuse','0685T2000-01',NULL,NULL,NULL,NULL,'C3165974',NULL,'active','Device:Fuse','Fuse:Fuse_1206_3216Metric');
CREATE TABLE ic_analog (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,
    function           TEXT,             -- 'opamp' | 'comparator' | 'optocoupler' | ...
    channels           TEXT,             -- e.g. '2' (dual), or number of isolation channels
    voltage            TEXT,             -- supply range, or isolation voltage
    bandwidth          TEXT,             -- GBW for amps; data rate for optocouplers
    pin_count          INTEGER,
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO ic_analog VALUES('ICA-OPAMP-TLC082-1','Dual JFET-input op-amp SOIC-8 (TI TLC082/TLC072)','TLC082','opamp','2','5-16V','10MHz GBW',8,'SOIC-8','Texas Instruments','TLC072IDR','Texas Instruments','TLC072AIDR','Texas Instruments','TLC082IDR','C118202',NULL,'active','Amplifier_Operational:TL072','Package_SO:SOIC-8_3.9x4.9mm_P1.27mm');
INSERT INTO ic_analog VALUES('ICA-OPTO-ACPL224-1','Dual-channel AC-input transistor-output optocoupler SO-8 (Broadcom ACPL-224-500E)','ACPL-224','optocoupler','2','3.75kV iso',NULL,8,'SO-8','Broadcom','ACPL-224-500E',NULL,NULL,NULL,NULL,'C6795848',NULL,'active','Isolator:LTV-824','Package_SO:SOIC-8_3.9x4.9mm_P1.27mm');
CREATE TABLE varistors (
    internal_pn        TEXT PRIMARY KEY,
    description        TEXT NOT NULL,
    value              TEXT NOT NULL,    -- varistor (breakdown) voltage, e.g. '30V'
    v_working_dc       TEXT,             -- max continuous DC working voltage
    v_clamp            TEXT,             -- clamping voltage
    energy             TEXT,             -- max transient energy (J)
    i_peak             TEXT,             -- peak surge current
    package            TEXT,
    manufacturer       TEXT,
    mpn                TEXT,
    manufacturer_alt1  TEXT,
    mpn_alt1           TEXT,
    manufacturer_alt2  TEXT,
    mpn_alt2           TEXT,
    lcsc_pn            TEXT,
    datasheet          TEXT,
    status             TEXT NOT NULL DEFAULT 'active'
                           CHECK (status IN ('active','nonpreferred','obsolete')),
    symbols            TEXT NOT NULL,
    footprints         TEXT NOT NULL
);
INSERT INTO varistors VALUES('VAR-1206-VC120614-1','Multilayer varistor 1206, 18.5V Vbr, 14VDC/10VAC working, 32V clamp, 150A (AVX VC120614D300DP)','18.5V','14V','32V','0.4J','150A','1206','AVX','VC120614D300DP',NULL,NULL,NULL,NULL,'C597753',NULL,'active','Device:Varistor','Resistor_SMD:R_1206_3216Metric');
INSERT INTO varistors VALUES('VAR-1206-B72520-1','Multilayer varistor 1206, 68V Vbr, 56VDC/40VAC working, 110V clamp, 100A (TDK/EPCOS B72520T0400K062)','68V','56V','110V','0.5J','100A','1206','TDK','B72520T0400K062',NULL,NULL,NULL,NULL,'C2935553',NULL,'active','Device:Varistor','Resistor_SMD:R_1206_3216Metric');
CREATE INDEX idx_fuses_mpn ON fuses(mpn);
CREATE VIEW fuses_active AS SELECT * FROM fuses WHERE status = 'active';
CREATE INDEX idx_resistors_mpn      ON resistors(mpn);
CREATE INDEX idx_capacitors_mpn     ON capacitors(mpn);
CREATE INDEX idx_inductors_mpn      ON inductors(mpn);
CREATE INDEX idx_diodes_mpn         ON diodes(mpn);
CREATE INDEX idx_ic_power_mpn       ON ic_power(mpn);
CREATE INDEX idx_ic_logic_mpn       ON ic_logic(mpn);
CREATE INDEX idx_connectors_mpn     ON connectors(mpn);
CREATE INDEX idx_rf_components_mpn  ON rf_components(mpn);
CREATE INDEX idx_crystals_mpn       ON crystals(mpn);
CREATE INDEX idx_transistors_mpn    ON transistors(mpn);
CREATE INDEX idx_ic_mcu_mpn         ON ic_mcu(mpn);
CREATE INDEX idx_modules_mpn        ON modules(mpn);
CREATE INDEX idx_ic_analog_mpn      ON ic_analog(mpn);
CREATE INDEX idx_varistors_mpn      ON varistors(mpn);
CREATE VIEW resistors_active     AS SELECT * FROM resistors     WHERE status = 'active';
CREATE VIEW capacitors_active    AS SELECT * FROM capacitors    WHERE status = 'active';
CREATE VIEW inductors_active     AS SELECT * FROM inductors     WHERE status = 'active';
CREATE VIEW diodes_active        AS SELECT * FROM diodes        WHERE status = 'active';
CREATE VIEW ic_power_active      AS SELECT * FROM ic_power      WHERE status = 'active';
CREATE VIEW ic_logic_active      AS SELECT * FROM ic_logic      WHERE status = 'active';
CREATE VIEW connectors_active    AS SELECT * FROM connectors    WHERE status = 'active';
CREATE VIEW rf_components_active AS SELECT * FROM rf_components WHERE status = 'active';
CREATE VIEW crystals_active      AS SELECT * FROM crystals      WHERE status = 'active';
CREATE VIEW transistors_active   AS SELECT * FROM transistors   WHERE status = 'active';
CREATE VIEW ic_mcu_active        AS SELECT * FROM ic_mcu        WHERE status = 'active';
CREATE VIEW modules_active       AS SELECT * FROM modules       WHERE status = 'active';
CREATE VIEW ic_analog_active     AS SELECT * FROM ic_analog     WHERE status = 'active';
CREATE VIEW varistors_active     AS SELECT * FROM varistors     WHERE status = 'active';
CREATE INDEX idx_switches_mpn ON switches(mpn);
CREATE VIEW switches_active AS
    SELECT * FROM switches WHERE status = 'active';
COMMIT;
