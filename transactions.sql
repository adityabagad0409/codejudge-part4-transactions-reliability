-- CodeJudge Part 4: Transaction Scenarios
-- DBMS: SQLite

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS submissions_txn;
DROP TABLE IF EXISTS test_results_txn;
DROP TABLE IF EXISTS enrollments_txn;
DROP TABLE IF EXISTS regrade_requests_txn;

CREATE TABLE submissions_txn AS SELECT * FROM submissions;
CREATE TABLE test_results_txn AS SELECT * FROM test_results;
CREATE TABLE enrollments_txn AS SELECT * FROM enrollments;
CREATE TABLE regrade_requests_txn AS SELECT * FROM regrade_requests;

-- =====================================================
-- Scenario 1: Student submits a solution and test-result row is inserted.
-- Expected final state: Both rows persist because the transaction commits.
-- =====================================================
BEGIN TRANSACTION;

INSERT INTO submissions_txn (
    submission_id,
    student_id,
    problem_id,
    contest_id,
    language,
    submitted_at,
    status,
    score
)
VALUES (
    900001,
    1,
    1,
    NULL,
    'Python',
    datetime('now'),
    'successful',
    100
);

INSERT INTO test_results_txn (
    result_id,
    submission_id,
    test_case_id,
    result_status,
    runtime_ms,
    memory_kb,
    score_awarded
)
VALUES (
    910001,
    900001,
    1,
    'passed',
    12,
    1024,
    100
);

COMMIT;

-- =====================================================
-- Scenario 2: Invalid enrollment is rolled back.
-- Expected final state: The enrollment row does not persist.
-- =====================================================
BEGIN TRANSACTION;

INSERT INTO enrollments_txn (
    enrollment_id,
    student_id,
    course_id,
    enrollment_date,
    enrollment_status
)
VALUES (
    920001,
    999999,
    1,
    date('now'),
    'active'
);

-- Validation fails because student_id 999999 is assumed invalid.
ROLLBACK;

-- =====================================================
-- Scenario 3: Score correction with SAVEPOINT and partial rollback.
-- Expected final state: Score change remains, but status change is rolled back.
-- =====================================================
BEGIN TRANSACTION;

UPDATE submissions_txn
SET score = 85
WHERE submission_id = 1;

SAVEPOINT score_update_done;

UPDATE submissions_txn
SET status = 'successful'
WHERE submission_id = 1;

-- Suppose status validation fails, but the score correction is still valid.
ROLLBACK TO score_update_done;
RELEASE score_update_done;

COMMIT;

-- =====================================================
-- Scenario 4: Regrade request resolved and submission score updated safely.
-- Expected final state: Regrade request and submission score are updated together.
-- =====================================================
BEGIN TRANSACTION;

UPDATE regrade_requests_txn
SET status = 'approved',
    resolved_at = datetime('now')
WHERE request_id = 1
  AND status = 'open';

UPDATE submissions_txn
SET score = 95,
    status = 'successful'
WHERE submission_id = (
    SELECT submission_id
    FROM regrade_requests_txn
    WHERE request_id = 1
);

COMMIT;

