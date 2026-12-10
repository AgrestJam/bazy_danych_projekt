# Raport - 17.12.2026

## Cel
Dodanie logiki bazodanowej: funkcji, triggerow i rol.

## Zmiany wzgledem poprzedniego folderu (`26_12_10`)
- Dodano `functions_triggers.sql`:
  - trigger blokujacy UPDATE/DELETE na `movements`,
  - trigger ustawiajacy `ordered_at`/`received_at` w `order_items`,
  - funkcje `apply_stock_delta` i `apply_movement` aktualizujace `stock`.
- Dodano `roles.sql` (role `app_user`, `app_moderator`, `app_admin` i uprawnienia).
- Dodano `test_logic.sql` do testowania triggerow/funkcji.
- Rozszerzono `create_db.sql` o ladowanie `functions_triggers.sql` i `roles.sql`.
