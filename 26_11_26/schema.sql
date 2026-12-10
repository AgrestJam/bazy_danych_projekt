-- Wspoldzielony Magazyn Elektroniki - schemat PostgreSQL
-- Zgodny z Raport26_11_19_rev3 / magazyn_2026-12-03T07_16_59.094Z.sql

BEGIN;

CREATE TYPE movement_kind AS ENUM (
    'borrow',
    'return',
    'transfer',
    'add',
    'remove'
);

CREATE TABLE IF NOT EXISTS users (
    id            SERIAL PRIMARY KEY,
    name          TEXT NOT NULL,
    username      TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role          TEXT NOT NULL DEFAULT 'user'
);

CREATE TABLE IF NOT EXISTS components (
    id          SERIAL PRIMARY KEY,
    name        TEXT NOT NULL,
    part_number TEXT,
    description TEXT
);

CREATE TABLE IF NOT EXISTS stock (
    id           SERIAL PRIMARY KEY,
    component_id INTEGER NOT NULL REFERENCES components(id) ON UPDATE NO ACTION ON DELETE NO ACTION,
    owner_id     INTEGER NOT NULL REFERENCES users(id) ON UPDATE NO ACTION ON DELETE NO ACTION,
    location     TEXT,
    qty          INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS movements (
    id           SERIAL PRIMARY KEY,
    ts           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    kind         movement_kind NOT NULL,
    component_id INTEGER NOT NULL REFERENCES components(id) ON UPDATE NO ACTION ON DELETE NO ACTION,
    holder_id    INTEGER NOT NULL REFERENCES users(id) ON UPDATE NO ACTION ON DELETE NO ACTION,
    location     TEXT,
    qty          INTEGER NOT NULL,
    note         TEXT
);

CREATE TABLE IF NOT EXISTS order_items (
    id           SERIAL PRIMARY KEY,
    component_id INTEGER NOT NULL REFERENCES components(id) ON UPDATE NO ACTION ON DELETE NO ACTION,
    qty          INTEGER NOT NULL,
    unit_cost    NUMERIC(10,2),
    supplier     TEXT,
    note         TEXT,
    status       TEXT NOT NULL DEFAULT 'cart',
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by   INTEGER NOT NULL REFERENCES users(id) ON UPDATE NO ACTION ON DELETE NO ACTION,
    ordered_at   TIMESTAMPTZ,
    received_at  TIMESTAMPTZ
);

COMMIT;
