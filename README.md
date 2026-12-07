# PesaPap Growth Analytics

**Author:** EUNICE LIVINGPROOF | **Cohort:** 1MILDEVS

## Summary

PesaPap is a Kenyan digital-payments start-up. This project gives the growth team a KPI scorecard, SQL answers to specific business questions, RFM and cohort retention analysis, and an A/B test of a simplified onboarding screen. It starts from data validation (a signup-date problem is found and quantified), builds a SQLite database from the generated CSVs, and ends with a one-page growth memo in `reports/growth_memo.md`.

## Tables

| Table | Primary key | Foreign key | Description |
|---|---|---|---|
| `users` | `user_id` | none | One row per registered user: `signup_date`, `county`, `acquisition_channel` |
| `transactions` | `txn_id` | `user_id` references `users(user_id)` | One row per payment: `txn_date`, `amount` |
| `experiment` | `user_id` | `user_id` references `users(user_id)` | One row per user in the onboarding test: the group (A or B) and whether the user converted |

## How to run

    pip install -r requirements.txt
    python generate_data.py
    jupyter nbconvert --to notebook --execute --inplace pesapap_analysis.ipynb

`generate_data.py` (seed 77) writes `users.csv`, `transactions.csv` and `experiment.csv`. The notebook builds `pesapap.db` from them and runs every query in `sql/queries.sql` with `pd.read_sql`. The CSVs and the database are not committed.

## Headline recommendation

Do not roll out yet: the simplified onboarding screen lifted conversion from 10.5% to 13.8% (+3.3 points, p = 0.0061), worth about 26 extra users a month.

See [reports/growth_memo.md](reports/growth_memo.md) for the full memo (Result, Impact, Recommendation, Caveats).
