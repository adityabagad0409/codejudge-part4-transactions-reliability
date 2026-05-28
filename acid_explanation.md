# ACID Explanation

This explanation uses Scenario 2 from `transactions.sql`, where an invalid enrollment is inserted and then rolled back.

## Atomicity

The enrollment operation is treated as one complete unit. Since validation fails for the inserted `student_id`, the transaction is rolled back and no partial enrollment remains.

## Consistency

The rollback protects the database from accepting an enrollment for a missing student. This preserves the relationship rule that every enrollment should reference a valid student and course.

## Isolation

While the transaction is running, other database work should not depend on the uncommitted invalid enrollment. The invalid intermediate state is not treated as a final database state.

## Durability

If the transaction had committed successfully, the enrollment would remain stored after the commit. Since this scenario uses `ROLLBACK`, durability does not apply to the invalid row because it is intentionally not saved.

