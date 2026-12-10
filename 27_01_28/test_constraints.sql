-- Testy ograniczen (PostgreSQL, nowa struktura)
-- Uruchamiaj po schema.sql. Bloki "POWINNO PRZEJSC" sa w transakcji i rollback.

BEGIN;
-- POWINNO PRZEJSC
INSERT INTO users (name, username, password_hash, role)
VALUES ('Test User', 'test_user', 'hash_test', 'user');

INSERT INTO components (name, part_number, description)
VALUES ('Kondensator 10uF', 'CAP-10UF', 'Elektrolityczny');

INSERT INTO stock (component_id, owner_id, location, qty)
VALUES (1, 1, 'pokoj 101, test', 5);

INSERT INTO movements (kind, component_id, holder_id, location, qty, note)
VALUES ('add', 1, 1, 'pokoj 101, test', 5, 'test');

INSERT INTO order_items (component_id, qty, unit_cost, supplier, note, status, created_by)
VALUES (1, 2, 1.50, 'Botland', 'test', 'cart', 1);
ROLLBACK;

-- POWINNO NIE PRZEJSC (uruchamiaj pojedynczo):
-- INSERT INTO users (name, username, password_hash, role) VALUES ('X', 'ala', 'h', 'user'); -- username UNIQUE
-- INSERT INTO movements (kind, component_id, holder_id, location, qty) VALUES ('bad', 1, 1, 'x', 1); -- enum
-- INSERT INTO order_items (component_id, qty, status, created_by) VALUES (1, 1, 'cart', 999); -- FK created_by
