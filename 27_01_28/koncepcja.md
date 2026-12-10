# Koncepcja Projektu Bazy Danych - Wspoldzielony Magazyn Elektroniki

## 1. Problem
Baza wspiera wspoldzielenie komponentow elektronicznych w grupie studentow. Rozwiazuje problem rozproszonego sprzetu, braku informacji kto jest wlascicielem i gdzie element lezy, oraz chaotycznych wspolnych zakupow.

## 2. Tabele (zgodne z Raport26_11_19_rev3 / magazyn_2026 SQL)

### `users`
| Kolumna | Typ | Ograniczenia | Opis |
|---|---|---|---|
| id | SERIAL | PK | Id uzytkownika |
| name | TEXT | NOT NULL | Imie/pseudonim |
| username | TEXT | NOT NULL, UNIQUE | Login |
| password_hash | TEXT | NOT NULL | Hash hasla |
| role | TEXT | NOT NULL, DEFAULT 'user' | Rola |

### `components`
| Kolumna | Typ | Ograniczenia | Opis |
|---|---|---|---|
| id | SERIAL | PK | Id komponentu |
| name | TEXT | NOT NULL | Nazwa |
| part_number | TEXT | NULL | Oznaczenie katalogowe |
| description | TEXT | NULL | Opis |

### `stock`
| Kolumna | Typ | Ograniczenia | Opis |
|---|---|---|---|
| id | SERIAL | PK | Id pozycji |
| component_id | INTEGER | NOT NULL, FK -> components.id | Komponent |
| owner_id | INTEGER | NOT NULL, FK -> users.id | Wlasciciel |
| location | TEXT | NULL | Lokalizacja |
| qty | INTEGER | NOT NULL | Ilosc |

### `movements`
| Kolumna | Typ | Ograniczenia | Opis |
|---|---|---|---|
| id | SERIAL | PK | Id operacji |
| ts | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | Czas |
| kind | movement_kind | NOT NULL | ENUM: borrow,return,transfer,add,remove |
| component_id | INTEGER | NOT NULL, FK -> components.id | Komponent |
| holder_id | INTEGER | NOT NULL, FK -> users.id | Uzytkownik wykonujacy/posiadajacy |
| location | TEXT | NULL | Lokalizacja |
| qty | INTEGER | NOT NULL | Ilosc |
| note | TEXT | NULL | Notatka |

### `order_items`
| Kolumna | Typ | Ograniczenia | Opis |
|---|---|---|---|
| id | SERIAL | PK | Id pozycji zamowienia |
| component_id | INTEGER | NOT NULL, FK -> components.id | Komponent |
| qty | INTEGER | NOT NULL | Ilosc |
| unit_cost | NUMERIC(10,2) | NULL | Cena jednostkowa |
| supplier | TEXT | NULL | Dostawca |
| note | TEXT | NULL | Uwagi |
| status | TEXT | NOT NULL, DEFAULT 'cart' | Status |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | Utworzono |
| created_by | INTEGER | NOT NULL, FK -> users.id | Autor |
| ordered_at | TIMESTAMPTZ | NULL | Data zamowienia |
| received_at | TIMESTAMPTZ | NULL | Data odbioru |

## 3. Relacje (1:N)
1. `components (1) -> stock (N)` przez `component_id`
2. `users (1) -> stock (N)` przez `owner_id`
3. `components (1) -> movements (N)` przez `component_id`
4. `users (1) -> movements (N)` przez `holder_id`
5. `components (1) -> order_items (N)` przez `component_id`
6. `users (1) -> order_items (N)` przez `created_by`

## 4. Role
- `app_user`: odczyt danych magazynowych, dodawanie ruchow i wlasnych pozycji zakupowych.
- `app_moderator`: jw. + zarzadzanie stock/components/order_items.
- `app_admin`: pelne uprawnienia, zarzadzanie users.
