# Dokumentacja koncowa - Wspoldzielony Magazyn Elektroniki

## 1. Cel systemu
Baza danych wspiera wspoldzielenie komponentow elektronicznych: ewidencje komponentow, stan magazynowy, historie ruchow i liste zakupow.

## 2. Finalna struktura bazy (rev3)
Tabele: `users`, `components`, `stock`, `movements`, `order_items`.
Typ ENUM: `movement_kind` (`borrow`, `return`, `transfer`, `add`, `remove`).

Kluczowe pola:
- `users`: id, name, username, password_hash, role
- `components`: id, name, part_number, description
- `stock`: id, component_id, owner_id, location, qty
- `movements`: id, ts, kind, component_id, holder_id, location, qty, note
- `order_items`: id, component_id, qty, unit_cost, supplier, note, status, created_at, created_by, ordered_at, received_at

## 3. Relacje
- components 1:N stock/movements/order_items
- users 1:N stock (owner_id)
- users 1:N movements (holder_id)
- users 1:N order_items (created_by)

## 4. Ograniczenia i logika
- PK/FK zgodnie ze schematem SQL rev3.
- `movement_kind` jako ENUM.
- Trigger: blokada UPDATE/DELETE na `movements`.
- Trigger: automatyczne ustawianie `ordered_at`/`received_at` w `order_items`.
- Trigger/funkcja: aktualizacja `stock` na podstawie `movements` (add/remove/borrow/return).

## 5. Role
- `app_user`: SELECT + ograniczone INSERT/UPDATE.
- `app_moderator`: rozszerzone zarzadzanie danymi.
- `app_admin`: pelne uprawnienia.

## 6. Sposob uruchomienia
1. `psql -U postgres -f create_db.sql`
2. Opcjonalnie: `psql -U postgres -d magazyn_elektroniki -f demo_select.sql`
3. Testy: `test_constraints.sql`, `test_logic.sql`
