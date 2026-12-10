from pathlib import Path

USERS = [
    (1, 'Ala Kowalska', 'ala', 'hash_ala', 'admin'),
    (2, 'Bartek Nowak', 'bartek', 'hash_bartek', 'moderator'),
    (3, 'Celina Wisniewska', 'celina', 'hash_celina', 'user'),
    (4, 'Dawid Zielinski', 'dawid', 'hash_dawid', 'user'),
]
COMPONENTS = [
    (1, 'Rezystor 10k 1/4W', 'RES-10K-025', 'Rezystor THT 5%'),
    (2, 'Kondensator 100nF', 'CAP-100NF', 'Ceramiczny 50V'),
    (3, 'ESP32 DevKit', 'ESP32-DEVKITC', 'Modul WiFi+BT'),
    (4, 'Dioda LED 5mm czerwona', 'LED-RED-5MM', '20mA'),
    (5, 'Czujnik DHT22', 'DHT22', 'Temperatura i wilgotnosc'),
    (6, 'Przewody DuPont M-M', 'DUPONT-MM-40', 'Zestaw 40 szt.'),
]
STOCK = [
    (1, 1, 1, 'pokoj 101, szuflada A', 180),
    (2, 1, 1, 'pokoj 103, pudelko pozyczone', 20),
    (3, 2, 2, 'pokoj 102, organizer', 80),
    (4, 3, 3, 'pokoj 103, biurko', 1),
    (5, 4, 1, 'pokoj 104, warsztat', 50),
    (6, 5, 2, 'pokoj 103, pudelko projektowe', 1),
    (7, 6, 4, 'pokoj 105, woreczek', 40),
]
MOVEMENTS = [
    (1, '2026-11-20 10:00:00+01', 'add', 1, 1, 'pokoj 101, szuflada A', 200, 'Zakup poczatkowy'),
    (2, '2026-11-20 11:00:00+01', 'add', 2, 2, 'pokoj 102, organizer', 80, 'Zakup poczatkowy'),
    (3, '2026-11-21 09:30:00+01', 'add', 3, 3, 'pokoj 103, biurko', 1, 'Prywatny modul'),
    (4, '2026-11-22 14:15:00+01', 'borrow', 1, 3, 'pokoj 103, pudelko pozyczone', 20, 'Pozyczka na projekt'),
    (5, '2026-11-23 16:00:00+01', 'add', 4, 1, 'pokoj 104, warsztat', 50, 'Wspolny zakup'),
    (6, '2026-11-24 18:20:00+01', 'transfer', 5, 3, 'pokoj 103, pudelko projektowe', 1, 'Przekazanie czujnika'),
    (7, '2026-11-25 12:00:00+01', 'add', 6, 4, 'pokoj 105, woreczek', 40, 'Nowe przewody'),
]
ORDER_ITEMS = [
    (1, 1, 100, 0.05, 'Botland', 'Uzupelnienie rezystorow', 'ordered', '2026-11-19 12:00:00+01', 1, '2026-11-19 13:00:00+01', None),
    (2, 3, 2, 39.90, 'Botland', 'Na warsztaty IoT', 'cart', '2026-11-25 09:00:00+01', 3, None, None),
    (3, 5, 1, 29.99, 'AliExpress', 'Czujnik zapasowy', 'received', '2026-11-18 08:00:00+01', 2, '2026-11-18 09:00:00+01', '2026-11-24 17:00:00+01'),
    (4, 2, 50, 0.12, 'TME', 'Uzupelnienie kondensatorow', 'cart', '2026-11-26 10:00:00+01', 4, None, None),
]

def sql_str(v):
    if v is None: return 'NULL'
    if isinstance(v, bool): return 'TRUE' if v else 'FALSE'
    if isinstance(v, (int, float)): return str(v)
    return "'" + str(v).replace("'", "''") + "'"

def insert(table, cols, rows):
    vals = ',\n'.join('(' + ', '.join(sql_str(v) for v in r) + ')' for r in rows)
    return f"INSERT INTO {table} ({', '.join(cols)}) OVERRIDING SYSTEM VALUE VALUES\n{vals};\n"

out = ["BEGIN;\nSET session_replication_role = 'replica';\n\n"]
out.append(insert('users', ['id','name','username','password_hash','role'], USERS))
out.append("SELECT setval(pg_get_serial_sequence('users','id'), (SELECT MAX(id) FROM users));\n\n")
out.append(insert('components', ['id','name','part_number','description'], COMPONENTS))
out.append("SELECT setval(pg_get_serial_sequence('components','id'), (SELECT MAX(id) FROM components));\n\n")
out.append(insert('stock', ['id','component_id','owner_id','location','qty'], STOCK))
out.append("SELECT setval(pg_get_serial_sequence('stock','id'), (SELECT MAX(id) FROM stock));\n\n")
out.append(insert('movements', ['id','ts','kind','component_id','holder_id','location','qty','note'], MOVEMENTS))
out.append("SELECT setval(pg_get_serial_sequence('movements','id'), (SELECT MAX(id) FROM movements));\n\n")
out.append(insert('order_items', ['id','component_id','qty','unit_cost','supplier','note','status','created_at','created_by','ordered_at','received_at'], ORDER_ITEMS))
out.append("SELECT setval(pg_get_serial_sequence('order_items','id'), (SELECT MAX(id) FROM order_items));\n\n")
out.append("SET session_replication_role = 'origin';\nCOMMIT;\n")
Path('seed.sql').write_text(''.join(out), encoding='utf-8')
print('Wygenerowano seed.sql')
