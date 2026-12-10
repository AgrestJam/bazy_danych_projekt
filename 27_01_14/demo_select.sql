-- Proste SELECT-y demonstrujace dzialanie bazy

-- 1. Lista uzytkownikow
SELECT id, name, username, role FROM users ORDER BY id;

-- 2. Katalog komponentow
SELECT id, name, part_number, description FROM components ORDER BY id;

-- 3. Stan magazynowy z relacjami
SELECT
    s.id,
    c.name AS component,
    u.name AS owner,
    s.location,
    s.qty
FROM stock s
JOIN components c ON c.id = s.component_id
JOIN users u ON u.id = s.owner_id
ORDER BY s.id;

-- 4. Historia operacji
SELECT
    m.id,
    m.ts,
    m.kind,
    c.name AS component,
    u.name AS holder,
    m.location,
    m.qty,
    m.note
FROM movements m
JOIN components c ON c.id = m.component_id
JOIN users u ON u.id = m.holder_id
ORDER BY m.ts, m.id;

-- 5. Lista zakupowa
SELECT
    oi.id,
    c.name AS component,
    oi.qty,
    oi.unit_cost,
    oi.supplier,
    oi.status,
    u.name AS created_by
FROM order_items oi
JOIN components c ON c.id = oi.component_id
JOIN users u ON u.id = oi.created_by
ORDER BY oi.id;
