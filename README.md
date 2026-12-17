# Bazy Danych - Projekt (Shared Electronics Inventory)

University database project (PostgreSQL) for a **shared electronics components inventory** used by a group of students.

The repository contains the project concept/report materials and SQL scripts evolving across lab/project classes.

## What the project models
- Users/roles in the system
- Shared catalog of electronic components
- Stock records (owner vs current holder/location/quantity)
- Movement history (receive/transfer/ownership change/consume)
- Shared shopping/order list

The main design goal is to track **who owns a component** and **who currently has it**, with an auditable history of operations.

## Repository contents
- `wprowadzenie 19.11.md` - initial project concept (problem, tables, constraints, relations, roles)
- `wymagania.txt` - course/project requirements checklist
- `26_11_19/` ... `27_01_28/` - incremental SQL/scripts from classes (schema, seed, functions/triggers, roles, tests, demos)

The most complete snapshot is in the latest dated folder (e.g. `27_01_28/`), typically including:
- `schema.sql` / `create_db.sql`
- `seed.sql`
- `functions_triggers.sql`
- `roles.sql`
- `test_logic.sql` / `test_constraints.sql`
- `demo_select.sql`

## How to run (PostgreSQL)
1. Install PostgreSQL (and `psql`).
2. Create an empty database.
3. Run scripts from a chosen snapshot folder in order (typical order):

```bash
psql -U <user> -d <database> -f schema.sql
psql -U <user> -d <database> -f functions_triggers.sql
psql -U <user> -d <database> -f roles.sql
psql -U <user> -d <database> -f seed.sql
```

Optional:
```bash
psql -U <user> -d <database> -f test_logic.sql
psql -U <user> -d <database> -f test_constraints.sql
psql -U <user> -d <database> -f demo_select.sql
```

> Note: some scripts/folders may reflect classroom iterations. If a script depends on another file name in the same folder, use the files from that folder together.

## Status
Course project archive kept in its original working/study state (no redesign/upgrade pass).
