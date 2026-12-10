# Checklista poprawek

- [x] Schemat: 5 tabel + ENUM `movement_kind`.
- [x] `users`: id, name, username, password_hash, role.
- [x] `components`: id, name, part_number, description.
- [x] `stock`: id, component_id, owner_id, location, qty.
- [x] `movements`: id, ts, kind, component_id, holder_id, location, qty, note.
- [x] `order_items`: pola zgodne ze schematem (created_by NOT NULL).
- [x] Seed i demo SELECT zgodne z polami schematu.
- [x] Funkcje/triggery/role/testy zgodne ze schematem.
