-- CodeJudge Part 4: Safe UPDATE Operations
-- DBMS: SQLite

DROP TABLE IF EXISTS students_staging;
DROP TABLE IF EXISTS submissions_staging;
DROP TABLE IF EXISTS operation_requests_staging;

CREATE TABLE students_staging AS SELECT * FROM students;
CREATE TABLE submissions_staging AS SELECT * FROM submissions;
CREATE TABLE operation_requests_staging AS SELECT * FROM operation_requests;

-- =====================================================
-- Safe UPDATE 1: Correct invalid email values in staging.
-- Safe WHERE reason: Targets only rows where email is NULL, blank, or fails a basic email pattern.
-- =====================================================
SELECT student_id, email
FROM students_staging
WHERE email IS NULL OR TRIM(email) = '' OR email NOT LIKE '%@%.%';

UPDATE students_staging
SET email = 'needs_review_' || student_id || '@codejudge.local'
WHERE email IS NULL OR TRIM(email) = '' OR email NOT LIKE '%@%.%';

SELECT student_id, email
FROM students_staging
WHERE email LIKE 'needs_review_%@codejudge.local';

-- =====================================================
-- Safe UPDATE 2: Correct negative scores in staging.
-- Safe WHERE reason: Targets only impossible negative score values.
-- =====================================================
SELECT submission_id, score
FROM submissions_staging
WHERE score < 0;

UPDATE submissions_staging
SET score = 0
WHERE score < 0;

SELECT submission_id, score
FROM submissions_staging
WHERE score < 0;

-- =====================================================
-- Safe UPDATE 3: Cap scores greater than 100 in staging.
-- Safe WHERE reason: Targets only values outside the assignment score range.
-- =====================================================
SELECT submission_id, score
FROM submissions_staging
WHERE score > 100;

UPDATE submissions_staging
SET score = 100
WHERE score > 100;

SELECT submission_id, score
FROM submissions_staging
WHERE score > 100;

-- =====================================================
-- Safe UPDATE 4: Mark full-score pending submissions as successful.
-- Safe WHERE reason: Requires both score = 100 and current status not already successful.
-- =====================================================
SELECT submission_id, score, status
FROM submissions_staging
WHERE score = 100
  AND status <> 'successful';

UPDATE submissions_staging
SET status = 'successful'
WHERE score = 100
  AND status <> 'successful';

SELECT submission_id, score, status
FROM submissions_staging
WHERE score = 100
  AND status = 'successful';

-- =====================================================
-- Safe UPDATE 5: Move validated operation requests to executed after execution timestamp exists.
-- Extra example for workflow reliability.
-- Safe WHERE reason: Updates only validated requests that already have an execution time.
-- =====================================================
SELECT operation_request_id, status, executed_at
FROM operation_requests_staging
WHERE status = 'validated'
  AND executed_at IS NOT NULL;

UPDATE operation_requests_staging
SET status = 'executed'
WHERE status = 'validated'
  AND executed_at IS NOT NULL;

SELECT operation_request_id, status, executed_at
FROM operation_requests_staging
WHERE status = 'executed'
  AND executed_at IS NOT NULL;

