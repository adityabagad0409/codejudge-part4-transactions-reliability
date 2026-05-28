# CodeJudge Transactions & Reliability - Part 4

## Objective

Perform safe database modifications and demonstrate transaction reliability concepts.

## Files

| File | Purpose |
|---|---|
| `safe_updates.sql` | Four safe UPDATE operations with before/after checks |
| `safe_deletes.sql` | Two safe DELETE operations with verification |
| `transactions.sql` | Transaction scenarios using COMMIT, ROLLBACK, and SAVEPOINT |
| `acid_explanation.md` | ACID explanation based on a transaction scenario |
| `incident_note.md` | Reliability incident note for a risky database operation |

## Safety Rule

All destructive or corrective operations are demonstrated on staging tables or inside transactions. Original imported tables should not be modified directly.

