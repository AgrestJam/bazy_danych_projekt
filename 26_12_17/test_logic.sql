-- Testy funkcji/triggerow (nowa struktura)

-- 1. add zwieksza stock
BEGIN;
INSERT INTO movements (kind, component_id, holder_id, location, qty, note)
VALUES ('add', 2, 2, 'pokoj 102, organizer', 10, 'Test add');
SELECT * FROM stock WHERE component_id=2 AND owner_id=2 AND location='pokoj 102, organizer';
ROLLBACK;

-- 2. borrow zmniejsza stock
BEGIN;
INSERT INTO movements (kind, component_id, holder_id, location, qty, note)
VALUES ('borrow', 1, 1, 'pokoj 101, szuflada A', 5, 'Test borrow');
SELECT * FROM stock WHERE component_id=1 AND owner_id=1 AND location='pokoj 101, szuflada A';
ROLLBACK;

-- 3. movements niemodyfikowalne
-- UPDATE movements SET note='x' WHERE id=1; -- powinno rzucic wyjatek
-- DELETE FROM movements WHERE id=1; -- powinno rzucic wyjatek

-- 4. trigger statusow zamowienia
BEGIN;
INSERT INTO order_items (component_id, qty, supplier, status, created_by)
VALUES (1, 1, 'Botland', 'ordered', 1) RETURNING id, status, ordered_at, received_at;
ROLLBACK;
