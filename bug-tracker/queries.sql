-- Bug tracker: changes and queries. Run this third.

--  1. Add a bug for the first project with today's date
INSERT INTO BUG (BUG_ID, BUG_TITLE, BUG_DESC, BUG_STATUS, BUG_PRIORITY, BUG_REPORTED_DATE, PROJ_ID)
VALUES (5, 'Broken Navigation', 'Some navigation links are not working correctly', 'Open', 'High', SYSDATE, 1);

COMMIT;

SELECT *
FROM BUG
WHERE BUG_TITLE = 'Broken Navigation';

--  2. Update the status of the "Crash on Launch" bug to "Closed"
UPDATE BUG
SET BUG_STATUS = 'Closed'
WHERE BUG_TITLE = 'Crash on Launch';

COMMIT;

SELECT *
FROM BUG
WHERE BUG_TITLE = 'Crash on Launch';

--  3. List all details for bugs reported for the "Mobile App" project
SELECT BUG.*
FROM BUG
JOIN PROJECT
ON BUG.PROJ_ID = PROJECT.PROJ_ID
WHERE PROJECT.PROJ_NAME = 'Mobile App';

--  4. List all bug assignments for all projects assigned after March 10, 2024
SELECT
    BUG.BUG_TITLE,
    DEVELOPER.DEV_FNAME,
    DEVELOPER.DEV_LNAME,
    ASSIGNMENT.ASSIGN_DATE,
    PROJECT.PROJ_NAME
FROM ASSIGNMENT
JOIN BUG
ON ASSIGNMENT.BUG_ID = BUG.BUG_ID
JOIN DEVELOPER
ON ASSIGNMENT.DEV_ID = DEVELOPER.DEV_ID
JOIN PROJECT
ON BUG.PROJ_ID = PROJECT.PROJ_ID
WHERE ASSIGNMENT.ASSIGN_DATE > DATE '2024-03-10'
ORDER BY ASSIGNMENT.ASSIGN_DATE;

--  5. List all "Dev" roles
SELECT *
FROM DEVELOPER
WHERE DEV_ROLE LIKE '%Dev%';

--  6. List the comments written by developers working on open or in-progress bugs
/*
   In our design, "working on a bug" is stored in ASSIGNMENT, not
   COMMENT, so we join through ASSIGNMENT. We match the comment on both
   BUG_ID and DEV_ID so we only get comments a developer wrote on a bug
   they're actually assigned to. Without ASSIGNMENT, anyone who just left
   a comment on an open bug would show up, even if they aren't working on it.
*/
SELECT
    "COMMENT".COMMENT_CONTENT,
    DEVELOPER.DEV_FNAME,
    DEVELOPER.DEV_LNAME,
    DEVELOPER.DEV_EMAIL,
    BUG.BUG_TITLE,              -- added the bug title for clarity
    BUG.BUG_STATUS
FROM "COMMENT"
JOIN ASSIGNMENT
ON "COMMENT".BUG_ID = ASSIGNMENT.BUG_ID
AND "COMMENT".DEV_ID = ASSIGNMENT.DEV_ID
JOIN DEVELOPER  ON ASSIGNMENT.DEV_ID = DEVELOPER.DEV_ID
JOIN BUG        ON ASSIGNMENT.BUG_ID = BUG.BUG_ID
WHERE BUG.BUG_STATUS IN ('Open', 'In Progress');
