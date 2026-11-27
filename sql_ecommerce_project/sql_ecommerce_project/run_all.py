"""Builds ecommerce.db and runs every query file, printing the first rows of each result.
Usage:  python run_all.py
"""
import sqlite3, re, os
here = os.path.dirname(os.path.abspath(__file__))
if os.path.exists(os.path.join(here, "ecommerce.db")):
    os.remove(os.path.join(here, "ecommerce.db"))
con = sqlite3.connect(os.path.join(here, "ecommerce.db"))
for f in ("01_schema.sql", "02_seed_data.sql"):
    con.executescript(open(os.path.join(here, f), encoding="utf-8").read())
print("Database built: ecommerce.db\n")

for f in ("03_basic_queries.sql", "04_joins_aggregates.sql", "05_advanced_analytics.sql", "06_views_indexes_dml.sql"):
    text = open(os.path.join(here, f), encoding="utf-8").read()
    print("=" * 70, "\n", f, "\n", "=" * 70, sep="")
    title = ""
    for stmt in [s for s in text.split(";") if s.strip()]:
        m = re.findall(r"--\s*(Q\d+\..*)", stmt)
        if m: title = m[-1]
        body = "\n".join(l for l in stmt.splitlines() if not l.strip().startswith("--")).strip()
        if not body: continue
        kw = body.split()[0].upper()
        try:
            cur = con.execute(body)
            if kw in ("SELECT", "WITH", "EXPLAIN"):
                rows = cur.fetchmany(5)
                print(f"\n{title or kw}")
                print("  cols:", [d[0] for d in cur.description])
                for r in rows: print("  ", r)
        except sqlite3.Error as e:
            print("ERROR:", e, "\n", body[:200])
con.commit(); con.close()
