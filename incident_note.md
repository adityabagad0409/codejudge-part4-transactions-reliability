# Incident Note: Unsafe UPDATE Without WHERE Clause

## What Went Wrong

A developer accidentally ran:

```sql
UPDATE submissions
SET status = 'successful';
```

without a `WHERE` clause.

## Data Affected

Every row in `submissions` could be marked as successful, including failed, pending, compile-error, and wrong-answer submissions.

This would affect:

- contest rankings
- problem success rates
- student performance reports
- regrade decisions
- plagiarism investigations that depend on submission status

## Detection

The issue could be detected by comparing submission status counts before and after the update:

```sql
SELECT status, COUNT(*)
FROM submissions
GROUP BY status;
```

If the successful count suddenly equals the total number of submissions, the update likely damaged the data.

## Recovery

Recovery options:

- Use `ROLLBACK` if the update is still inside an open transaction.
- Restore the affected table from a recent backup.
- Compare against a staging copy or audit log and rebuild the original statuses.

## Prevention

- Always run a matching `SELECT` before an `UPDATE` or `DELETE`.
- Use transactions for all bulk changes.
- Add code review for destructive SQL scripts.
- Restrict write access on production-like databases.
- Keep backups before running repair scripts.

