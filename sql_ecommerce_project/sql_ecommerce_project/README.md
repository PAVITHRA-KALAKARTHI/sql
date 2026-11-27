# E-Commerce SQL Project

A complete, beginner-to-advanced SQL project built around an online store.
Works out-of-the-box on **SQLite** (no install needed with Python), and is easily portable to MySQL / PostgreSQL.

## Database design
| Table | Description |
|---|---|
| customers | 40 customers with city/state/signup date |
| categories | 6 product categories |
| products | 24 products with price and stock |
| orders | 150 orders (Pending / Shipped / Delivered / Cancelled) |
| order_items | Line items linking orders to products |

```
customers 1──* orders 1──* order_items *──1 products *──1 categories
```

## Files
| File | Contents |
|---|---|
| `01_schema.sql` | Tables, constraints, foreign keys, indexes |
| `02_seed_data.sql` | Sample data (INSERT statements) |
| `03_basic_queries.sql` | SELECT, WHERE, ORDER BY, LIKE, DISTINCT (Q1-Q7) |
| `04_joins_aggregates.sql` | JOINs, GROUP BY, HAVING, subqueries (Q8-Q15) |
| `05_advanced_analytics.sql` | CTEs, window functions, CASE, NTILE, LAG (Q16-Q22) |
| `06_views_indexes_dml.sql` | Views, UPDATE/DELETE, transactions, EXPLAIN |
| `run_all.py` | Builds `ecommerce.db` and runs every query |

## How to run
**Option A - Python (easiest):**
```
python run_all.py
```
**Option B - SQLite CLI:**
```
sqlite3 ecommerce.db < 01_schema.sql
sqlite3 ecommerce.db < 02_seed_data.sql
sqlite3 ecommerce.db < 03_basic_queries.sql
```
**Option C - GUI:** open `ecommerce.db` (after Option A) in *DB Browser for SQLite*.

## Porting to MySQL / PostgreSQL
- Remove `PRAGMA foreign_keys = ON;`
- `INTEGER PRIMARY KEY` -> `INT AUTO_INCREMENT PRIMARY KEY` (MySQL) / `SERIAL PRIMARY KEY` (PostgreSQL)
- `strftime('%Y-%m', d)` -> `DATE_FORMAT(d,'%Y-%m')` (MySQL) / `TO_CHAR(d,'YYYY-MM')` (PostgreSQL)
- `||` concatenation -> `CONCAT(a,' ',b)` in MySQL
- `BEGIN TRANSACTION` -> `START TRANSACTION` (MySQL) / `BEGIN` (PostgreSQL)

## Practice ideas
1. Find the repeat-purchase rate (customers with 2+ orders).
2. Compute the average days between signup and first order.
3. Build a stored procedure that places an order and reduces stock.
4. Add a `reviews` table and find the top-rated product per category.
