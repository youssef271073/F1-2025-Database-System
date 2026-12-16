# F1 2025 Database System

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![SQL Server](https://img.shields.io/badge/Microsoft%20SQL%20Server-2016%2B-CC2927.svg)
![T-SQL](https://img.shields.io/badge/T--SQL-consulting%20queries-00758F.svg)

A complete relational database for the **Formula 1 2025 season**, implemented in **Microsoft SQL Server (T-SQL)**. The design models the full race weekend lifecycle — from the season calendar and contracts down to lap times, penalties, tyre stints and pit stops — with realistic sample data, integrity constraints, views, triggers and a library of business queries.

| Metric | Count |
| --- | ---: |
| Tables | **34** |
| Constraints (total) | **154** |
| ├─ Primary keys | 32 |
| ├─ Foreign keys | 35 |
| ├─ CHECK constraints | 73 |
| └─ UNIQUE constraints | 14 |
| Views | **6** |
| Triggers | **25** |
| INSERT statements (sample data) | **139** |
| Business queries | **29** |

## Schema Domains

The schema is organised into five cohesive domains (built in five development chunks):

### 1. Calendar & Sessions
`SEASON` · `CIRCUIT` · `GRAND_PRIX` · `WEEKEND_SESSION` · `PRACTICE` · `QUALIFYING` · `SPRINT` · `RACE` · `GRAND_PRIX_AUDIT`

Seasons, circuits and Grand Prix events, broken down into weekend sessions (practice, qualifying, sprint, race), with an audit table maintained by triggers.

### 2. Teams, People & Contracts
`NATIONALITY` · `CONSTRUCTOR` · `DRIVER` · `DRIVER_NATIONALITY` · `STAFF` · `STAFF_NATIONALITY` · `TEAM_PRINCIPAL` · `RACE_ENGINEER` · `CONTRACT` · `CONTRACT_AUDIT`

Constructors, drivers and staff (team principals, race engineers) with nationality handling, contract records, and trigger-maintained contract auditing.

### 3. Car & Power Unit
`ENGINE_SUPPLIER` · `POWER_UNIT_COMPONENT` · `CAR` · `ALLOCATION_LIMIT` · `COMPONENT_ALLOCATION`

Cars per constructor/season and the power-unit component allocation system, including per-season allocation limits tracked per driver and component.

### 4. Results & Scoring
`Scoring_Rule` · `Point_Scheme` · `Result` · `Penalty` · `Lap_time`

Race results per session and driver, the points scheme used to compute standings, penalties issued against results, and per-lap timing data.

### 5. Tyre Strategy & Pit Stops
`TYRE_COMPOUND` · `GP_TYRE_ALLOCATION` · `TYRE_SET` · `STINT` · `PITSTOP`

Tyre compounds, per-Grand-Prix allocation and tyre sets, stints per result, and pit-stop records (duration, lap, safety-car flag, stop reason).

## Entity–Relationship Diagram

Full ERD across all five domains:

![Full ERD — all five chunks](docs/ERD-full-color.png)

A second full ERD layout is available in [`docs/ERD-full-5-chunks.png`](docs/ERD-full-5-chunks.png), plus a zoomed view of the Car & Power Unit domain in [`docs/ERD-car-power-unit.png`](docs/ERD-car-power-unit.png).

**Documents:**
- [`docs/EERD-with-attributes.pdf`](docs/EERD-with-attributes.pdf) — enhanced ERD including attributes

> Key: underlined columns are primary keys, shaded columns are foreign keys, and arrows point to the referenced table.

## Getting Started

### Prerequisites

- **Microsoft SQL Server** 2016 or newer
- **SQL Server Management Studio (SSMS)** (or `sqlcmd` / Azure Data Studio)

### Installation

1. Create a fresh database:

   ```sql
   CREATE DATABASE F1_2025;
   USE F1_2025;
   ```

2. Open [`sql/F1_2025_Master_Script.sql`](sql/F1_2025_Master_Script.sql) in SSMS.

3. Execute the script **top to bottom** (F5 / Execute). The script runs in this order:

   | Order | Section | Contents |
   | ---: | --- | --- |
   | 1 | Tables | 34 `CREATE TABLE` statements |
   | 2 | Alters & FKs | Column additions, CHECK constraints, cross-domain foreign keys |
   | 3 | Data | 139 `INSERT` statements (parent tables first) |
   | 4 | Views | 6 reporting views |
   | 5 | Triggers | 25 validation & audit triggers |
   | 6 | Queries | 29 business queries (SELECT) |

4. The final section runs the business queries — each `SELECT` answers a specific analytical question about the season data.

## Repository Structure

```
F1-2025-Database-System/
├── README.md
├── .gitignore
├── sql/
│   └── F1_2025_Master_Script.sql   # Full build script (tables → data → views → triggers → queries)
└── docs/
    ├── ERD-full-color.png          # Full ERD (colour)
    ├── ERD-full-5-chunks.png       # Full ERD (chunk layout)
    ├── ERD-car-power-unit.png      # Car & Power Unit domain detail
    └── EERD-with-attributes.pdf    # Enhanced ERD with attributes
```

## Design Highlights

- **Referential integrity everywhere** — 35 foreign keys with explicit `ON DELETE`/`ON UPDATE` behaviour, plus composite and cross-domain relationships.
- **Data-quality constraints** — 73 `CHECK` constraints enforce realistic ranges (dates within a season, positive budgets, valid enum-like values) and 14 `UNIQUE` constraints guard natural keys.
- **Audit trails** — `GRAND_PRIX_AUDIT` and `CONTRACT_AUDIT` are append-only log tables populated automatically by `INSERT`/`UPDATE`/`DELETE` triggers.
- **Validation triggers** — e.g. penalties cannot reference a lap beyond the completed laps of the corresponding result.
- **Reporting views** — driver contracts, constructor payroll, component usage, tyre-set usage and stint-level analysis (`VW_STINT_ORDER_PROBLEMS` flags inconsistent stint ordering).
- **Realistic sample data** — the full 2025 calendar, driver line-ups, constructors, results, penalties, lap times, tyre and pit-stop records.

## Tech Stack

- **Database:** Microsoft SQL Server
- **Language:** T-SQL (DDL, DML, views, triggers, constraints)
- **Tooling:** SQL Server Management Studio (SSMS)
- **Documentation:** hand-drawn & generated ERD diagrams (see `docs/`)

## License

MIT — see [`LICENSE`](LICENSE).
