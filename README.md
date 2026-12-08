# Fraud Detection SQL Lab

Eight SQL queries that find common fraud patterns in a digital lending and wallet business, run against a **fully synthetic** dataset you can open on your own computer.

Built by **Olasubomi Afonja, CFE**, Lead Fraud Analyst · [Portfolio](https://olasubomiafonja.github.io) · [Fraud typology playbook](https://github.com/olasubomiafonja/fraud-typology-playbook)

> Every customer, loan and transaction here is randomly generated. No real people, accounts or employer data are involved. Fraud patterns were planted on purpose so each query has something to find.

---

## What's in the dataset

| Table | Rows | What each row is |
|---|---|---|
| `customers` | 719 | A customer account: sign-up time, face ID (from selfie matching), device ID, payout bank account, KYC tier |
| `loans` | 964 | A loan: customer, disbursement time, amount in naira, status (`repaid`, `defaulted`, `current`) |
| `transactions` | 4,357 | A wallet transfer: customer, time, direction (`in` or `out`), amount, counterparty, counterparty bank |

Planted inside the normal customers are:

- 6 **loan-stacking rings**: one face behind several identities
- 4 **device farms**: one phone, many accounts
- 3 **collector accounts**: one payout account shared by several "different" borrowers
- 8 **mule accounts**: many senders in, everything out within minutes
- 10 **bust-outs**: good history, then a big loan and default
- **returning defaulters**: new accounts using the face of an earlier defaulter

---

## The queries

| # | File | What it finds | Found in the sample data |
|---|---|---|---|
| 01 | [`01_same_face_different_identity.sql`](queries/01_same_face_different_identity.sql) | One face behind several accounts, with defaults and value lost | 18 faces, including all 6 rings |
| 02 | [`02_device_farms.sql`](queries/02_device_farms.sql) | Devices shared by 3+ accounts, and how fast those accounts were opened | 4 device farms |
| 03 | [`03_shared_payout_account.sql`](queries/03_shared_payout_account.sql) | Bank accounts receiving loans for several customers | 3 collector accounts, 75–100% default rate |
| 04 | [`04_mule_rapid_in_out.sql`](queries/04_mule_rapid_in_out.sql) | 5+ senders in one day, 80%+ moved out within an hour | All 8 mules |
| 05 | [`05_shared_mule_beneficiary.sql`](queries/05_shared_mule_beneficiary.sql) | Outbound beneficiaries receiving from several customers | 3 end-of-chain accounts |
| 06 | [`06_bust_out.sql`](queries/06_bust_out.sql) | 3+ repaid loans, then a last loan at least 3× the earlier average | All 10 bust-outs |
| 07 | [`07_returning_defaulters.sql`](queries/07_returning_defaulters.sql) | New accounts whose face matches an earlier defaulter | 32 accounts |
| 08 | [`08_risk_summary.sql`](queries/08_risk_summary.sql) | A simple combined risk score per customer for an analyst queue | 119 customers to review |

Each query starts with a comment explaining the fraud logic in plain English.

---

## How to run it (no coding needed)

**Option 1: DB Browser for SQLite (free desktop app)**
1. Download and install it from [sqlitebrowser.org](https://sqlitebrowser.org).
2. Click **Open Database** and choose `fraud_lab.db` from this repository.
3. Go to the **Execute SQL** tab, paste in a query from the `queries` folder, and press ▶.

**Option 2: In your browser**
1. Go to [sqliteonline.com](https://sqliteonline.com).
2. Click **File → Open DB** and choose `fraud_lab.db`.
3. Paste a query and click **Run**.

To download `fraud_lab.db`, click it in the file list above, then click the **download** button (⬇) on the right.

The same data is also in `data/` as CSV files, if you'd rather use Excel, Google Sheets or another database.

---

## How I'd use these in a real fraud team

- **Test before going live.** Run a new rule against past data first to see how many genuine customers it would catch, not just how much fraud.
- **Thresholds are a starting point.** The numbers here (3+ accounts per device, 80% out within an hour) are illustrative. In practice I set them from reviewed cases.
- **Links beat single signals.** One shared device can be a family phone. A shared device plus a shared payout account plus fast defaults is a ring.
- **Feed the queue, not the block list.** Queries like 08 rank cases for an analyst to review. Automatic blocking is reserved for patterns with very high precision.

---

## Regenerating the data

`scripts/generate_data.py` creates the whole dataset from a fixed random seed, so anyone gets the same results:

```
python scripts/generate_data.py .
```

---

*Questions or ideas for new queries? Open an issue or reach me on [LinkedIn](https://linkedin.com/in/olasubomi-afonja).*
