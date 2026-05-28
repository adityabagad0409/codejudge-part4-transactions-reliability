-- CodeJudge Part 4: Safe DELETE Operations
-- DBMS: SQLite

DROP TABLE IF EXISTS enrollments_staging;
DROP TABLE IF EXISTS test_results_staging;
DROP TABLE IF EXISTS submissions_staging;
DROP TABLE IF EXISTS rejected_test_results;

CREATE TABLE enrollments_staging AS SELECT * FROM enrollments;
CREATE TABLE submissions_staging AS SELECT * FROM submissions;
CREATE TABLE test_results_staging AS SELECT * FROM test_results;

-- =====================================================
-- Safe DELETE 1: Delete duplicate enrollment records from staging.
-- Safe WHERE reason: Keeps MIN(rowid) for each student-course pair and deletes only extra copies.
-- =====================================================
SELECT student_id, course_id, COUNT(*) AS duplicate_count
FROM enrollments_staging
GROUP BY student_id, course_id
HAVING COUNT(*) > 1;

DELETE FROM enrollments_staging
WHERE rowid NOT IN (
    SELECT MIN(rowid)
    FROM enrollments_staging
    GROUP BY student_id, course_id
);

SELECT student_id, course_id, COUNT(*) AS duplicate_count
FROM enrollments_staging
GROUP BY student_id, course_id
HAVING COUNT(*) > 1;

-- =====================================================
-- Safe DELETE 2: Delete orphan test results from staging after copying them to a rejected table.
-- Safe WHERE reason: Deletes only rows whose submission_id is absent from submissions_staging.
-- =====================================================
CREATE TABLE rejected_test_results AS
SELECT tr.*
FROM test_results_staging tr
LEFT JOIN submissions_staging sub ON tr.submission_id = sub.submission_id
WHERE sub.submission_id IS NULL;

SELECT *
FROM test_results_staging
WHERE submission_id NOT IN (
    SELECT submission_id
    FROM submissions_staging
);

DELETE FROM test_results_staging
WHERE submission_id NOT IN (
    SELECT submission_id
    FROM submissions_staging
);

SELECT *
FROM test_results_staging
WHERE submission_id NOT IN (
    SELECT submission_id
    FROM submissions_staging
);

