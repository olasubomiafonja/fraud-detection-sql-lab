"""Generate a synthetic lending + wallet dataset with planted fraud patterns.
Everything is random and fictional. Seeded so results are reproducible."""
import csv, random, sqlite3, os, sys
from datetime import datetime, timedelta

random.seed(2026)
OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)

START = datetime(2026, 1, 1)
BANKS = ["Bank A", "Bank B", "Bank C", "Bank D", "Bank E", "Wallet F", "Wallet G"]

customers, loans, txns = [], [], []
cid = 1000
def new_customer(face=None, device=None, payout=None, signup=None, tier=1, note=""):
    global cid
    cid += 1
    c = dict(customer_id=f"C{cid}",
             signup_at=(signup or START + timedelta(days=random.randint(0, 300), minutes=random.randint(0, 1439))).strftime("%Y-%m-%d %H:%M"),
             face_id=face or f"F{cid}",
             device_id=device or f"D{cid}",
             payout_account=payout or f"{random.choice(BANKS)}-{random.randint(10**9, 10**10-1)}",
             kyc_tier=tier)
    customers.append(c)
    return c

lid = 5000
def add_loan(c, amount, status, days_after=None):
    global lid
    lid += 1
    s = datetime.strptime(c["signup_at"], "%Y-%m-%d %H:%M")
    d = s + timedelta(days=days_after if days_after is not None else random.randint(0, 20), hours=random.randint(0, 23))
    loans.append(dict(loan_id=f"L{lid}", customer_id=c["customer_id"], disbursed_at=d.strftime("%Y-%m-%d %H:%M"),
                      amount=amount, status=status))
    return d

tid = 90000
def add_txn(c, ts, direction, amount, counterparty, bank=None):
    global tid
    tid += 1
    txns.append(dict(txn_id=f"T{tid}", customer_id=c["customer_id"], txn_at=ts.strftime("%Y-%m-%d %H:%M"),
                     direction=direction, amount=amount, counterparty=counterparty, counterparty_bank=bank or random.choice(BANKS)))

# --- 1. Normal customers ---
normal = []
for _ in range(620):
    c = new_customer(tier=random.choice([1, 1, 2, 2, 3]))
    normal.append(c)
    n = random.choice([0, 1, 1, 2, 3])
    amt = random.choice([5000, 10000, 15000, 20000])
    for k in range(n):
        st = random.choices(["repaid", "defaulted", "current"], [85, 6, 9])[0] if k == n - 1 else random.choices(["repaid", "defaulted"], [95, 5])[0]
        add_loan(c, amt, st, days_after=k * 35 + random.randint(0, 5))
        amt = min(amt + 5000, 60000)
    s = datetime.strptime(c["signup_at"], "%Y-%m-%d %H:%M")
    for _ in range(random.randint(2, 12)):
        ts = s + timedelta(days=random.randint(0, 60), minutes=random.randint(0, 1439))
        add_txn(c, ts, random.choice(["in", "out"]), random.choice([2000, 5000, 8000, 12000, 25000, 40000]), f"P{random.randint(100000, 999999)}")

# --- 2. Loan stacking: same face, different identities, most defaulted ---
for ring in range(6):
    face = f"F-RING{ring+1}"
    size = random.randint(3, 6)
    base = START + timedelta(days=random.randint(10, 250))
    for i in range(size):
        c = new_customer(face=face, signup=base + timedelta(days=i * random.randint(3, 15), minutes=random.randint(0, 1439)))
        add_loan(c, random.choice([15000, 20000, 25000]), "defaulted" if i < size - 1 else "current", days_after=1)

# --- 3. Device farms: one device, many accounts ---
for farm in range(4):
    dev = f"D-FARM{farm+1}"
    base = START + timedelta(days=random.randint(20, 280))
    for i in range(random.randint(5, 9)):
        c = new_customer(device=dev, signup=base + timedelta(hours=i * random.randint(2, 30), minutes=random.randint(0, 59)))
        if random.random() < 0.7:
            add_loan(c, 10000, random.choices(["defaulted", "current"], [75, 25])[0], days_after=0)

# --- 4. Shared payout account across "different" customers ---
for grp in range(3):
    payout = f"Bank C-55500{grp}1234"
    for i in range(random.randint(4, 6)):
        c = new_customer(payout=payout)
        add_loan(c, 20000, random.choices(["defaulted", "repaid"], [80, 20])[0])

# --- 5. Mule accounts: many inbound senders, money out within minutes ---
mules = []
for m in range(8):
    c = new_customer(tier=1)
    mules.append(c)
    t0 = datetime.strptime(c["signup_at"], "%Y-%m-%d %H:%M") + timedelta(days=random.randint(1, 5), hours=10)
    total = 0; t = t0
    for k in range(random.randint(9, 18)):
        a = random.choice([30000, 45000, 50000, 75000, 100000])
        total += a
        t = t + timedelta(minutes=random.randint(1, 3))
        add_txn(c, t, "in", a, f"P{random.randint(100000, 999999)}")
    add_txn(c, t + timedelta(minutes=random.randint(4, 25)), "out", total - random.randint(0, 2000), f"BEN-MULE{m%3+1}", "Bank E")

# --- 6. Bust-out: good history then max loan and default ---
for b in range(10):
    c = new_customer(tier=2)
    for k, a in enumerate([10000, 15000, 20000, 25000]):
        add_loan(c, a, "repaid", days_after=k * 30)
    add_loan(c, 150000, "defaulted", days_after=125)

# --- 7. Returning defaulter: new identity, face matches an old defaulter ---
old_defaulters = [c for c in normal if any(l["customer_id"] == c["customer_id"] and l["status"] == "defaulted" for l in loans)][:12]
for od in old_defaulters:
    s = datetime.strptime(od["signup_at"], "%Y-%m-%d %H:%M") + timedelta(days=random.randint(40, 90))
    c = new_customer(face=od["face_id"], signup=s)
    add_loan(c, 20000, random.choices(["defaulted", "current"], [70, 30])[0], days_after=0)

# --- write CSVs + SQLite ---
tables = {"customers": customers, "loans": loans, "transactions": txns}
db = os.path.join(OUT, "fraud_lab.db")
if os.path.exists(db):
    os.remove(db)
con = sqlite3.connect(db)
for name, rows in tables.items():
    cols = list(rows[0].keys())
    with open(os.path.join(OUT, "data", f"{name}.csv") if os.path.isdir(os.path.join(OUT, "data")) else os.path.join(OUT, f"{name}.csv"), "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        w.writerows(rows)
    types = {"amount": "INTEGER", "kyc_tier": "INTEGER"}
    con.execute(f"CREATE TABLE {name} (" + ", ".join(f"{c} {types.get(c, 'TEXT')}" for c in cols) + ")")
    con.executemany(f"INSERT INTO {name} VALUES (" + ",".join("?" * len(cols)) + ")", [tuple(r[c] for c in cols) for r in rows])
con.commit()
for name in tables:
    print(name, con.execute(f"select count(*) from {name}").fetchone()[0])
con.close()
