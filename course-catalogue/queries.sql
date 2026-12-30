-- Course catalogue: 15 queries and two views. Run this third.

--  1. List the course codes and titles in the database.
SELECT
    CRS_CODE AS "Course Code",
    CRS_NAME AS "Course Title"
FROM COURSE
ORDER BY CRS_CODE;

--  2. List the textbooks for SEH300.
SELECT
    BOOK.BOOK_ISBN AS "ISBN",
    BOOK.BOOK_NAME AS "Textbook"
FROM CRS_BOOK
JOIN BOOK
ON CRS_BOOK.BOOK_ISBN = BOOK.BOOK_ISBN
WHERE CRS_BOOK.CRS_CODE = 'SEH300'
ORDER BY BOOK.BOOK_NAME;

--  3. List all textbook names and the number of courses that use each textbook.
/*
    LEFT OUTER JOIN keeps a textbook even if no course uses it (it would
    show 0).
*/
SELECT
    BOOK.BOOK_NAME AS "Textbook",
    COUNT(CRS_BOOK.CRS_CODE) AS "Number of Courses"
FROM BOOK
LEFT OUTER JOIN CRS_BOOK
ON BOOK.BOOK_ISBN = CRS_BOOK.BOOK_ISBN
GROUP BY BOOK.BOOK_ISBN, BOOK.BOOK_NAME
ORDER BY BOOK.BOOK_NAME;

--  4. List publishers for all textbooks of all courses.
--  Each course-textbook pair is listed with its publisher.
SELECT
    CRS_BOOK.CRS_CODE AS "Course Code",
    BOOK.BOOK_NAME AS "Textbook",
    BOOK.BOOK_PUBLISHER AS "Publisher"
FROM CRS_BOOK
JOIN BOOK
ON CRS_BOOK.BOOK_ISBN = BOOK.BOOK_ISBN
ORDER BY CRS_BOOK.CRS_CODE, BOOK.BOOK_NAME;

--  5. For all courses offered in 2257, list the section code, title, developer and teachers.
/*
    PROFESSOR is joined twice, so it needs two aliases: DEV is the professor
    who developed the course (from COURSE) and TCH is the professor who
    teaches the section (from SECT_PROF).
*/
SELECT
    SECT_PROF.CRS_CODE || '_' || SECT_PROF.SECT_CODE || '_' ||
        SECT_PROF.TERM_ID AS "Section code",
    COURSE.CRS_NAME AS "Course Title",
    DEV.PROF_FNAME || ' ' || DEV.PROF_LNAME AS "Developed By",
    TCH.PROF_FNAME || ' ' || TCH.PROF_LNAME AS "Taught By"
FROM SECT_PROF
JOIN COURSE
ON SECT_PROF.CRS_CODE = COURSE.CRS_CODE
JOIN PROFESSOR DEV
ON COURSE.CRS_DEV_PROF_ID = DEV.PROF_ID
JOIN PROFESSOR TCH
ON SECT_PROF.PROF_ID = TCH.PROF_ID
WHERE SECT_PROF.TERM_ID = 2257
ORDER BY COURSE.CRS_SEMESTER, SECT_PROF.CRS_CODE,
    SECT_PROF.SECT_CODE, TCH.PROF_ID;

--  6. List the course code, title and developer for courses that teach about 'circuit'.
/*
    LOWER makes the search case-insensitive, so "Circuits" in a title also
    matches.
*/
SELECT
    COURSE.CRS_CODE AS "Course Code",
    COURSE.CRS_NAME AS "Course Title",
    PROFESSOR.PROF_FNAME || ' ' || PROFESSOR.PROF_LNAME AS "Developed By"
FROM COURSE
JOIN PROFESSOR
ON COURSE.CRS_DEV_PROF_ID = PROFESSOR.PROF_ID
WHERE LOWER(COURSE.CRS_NAME) LIKE '%circuit%'
OR LOWER(COURSE.CRS_DESC) LIKE '%circuit%'
ORDER BY COURSE.CRS_CODE;

--  7. Create a view that lists all course codes, titles and their prerequisites.
/*
    COURSE is joined twice, so it needs two aliases: CRS is the course and
    PRE is its prerequisite.
*/
CREATE VIEW PREREQ_LIST AS
SELECT
    CRS.CRS_CODE,
    CRS.CRS_NAME,
    PRE.CRS_CODE AS PREREQ_CODE,
    PRE.CRS_NAME AS PREREQ_NAME
FROM CRS_PREREQ
JOIN COURSE CRS
ON CRS_PREREQ.CRS_CODE = CRS.CRS_CODE
JOIN COURSE PRE
ON CRS_PREREQ.PREREQ_CODE = PRE.CRS_CODE;

SELECT
    CRS_CODE AS "Course Code",
    CRS_NAME AS "Course Title",
    PREREQ_CODE AS "Prerequisite Code",
    PREREQ_NAME AS "Prerequisite Title"
FROM PREREQ_LIST
ORDER BY CRS_CODE, PREREQ_CODE;

--  8. List all courses that do NOT have a laboratory component.
SELECT
    CRS_CODE AS "Course Code",
    CRS_NAME AS "Course Title"
FROM COURSE
WHERE CRS_CODE NOT IN (
    SELECT CRS_METHOD.CRS_CODE
    FROM CRS_METHOD
    JOIN METHOD
    ON CRS_METHOD.METHOD_ID = METHOD.METHOD_ID
    WHERE METHOD.METHOD_NAME = 'Laboratory'
);

--  9. What is the total number of hours of all courses (over all 14 weeks)?
SELECT SUM(CRS_HRS_WK * CRS_NUM_WEEKS) AS "Total Hours"
FROM COURSE;

--  10. What is the total number of weekly hours of all courses offered in Fall 2025?
/*
    Each course offered in Fall 2025 is counted once, even if it has two
    sections (SEP350).
*/
SELECT SUM(CRS_HRS_WK) AS "Total Weekly Hours"
FROM COURSE
WHERE CRS_CODE IN (
    SELECT SECTION.CRS_CODE
    FROM SECTION
    JOIN TERM
    ON SECTION.TERM_ID = TERM.TERM_ID
    WHERE TERM.TERM_SEASON = 'Fall'
    AND TERM.TERM_YEAR = 2025
);

--  11. Which GA is taught in the highest number of courses?
/*
    >= ALL keeps the GA whose count is greater than or equal to every other
    count.
*/
SELECT
    GRAD_ATTR.GA_NAME AS "Graduate Attribute",
    COUNT(*) AS "Number of Courses"
FROM CRS_GA
JOIN GRAD_ATTR
ON CRS_GA.GA_NUM = GRAD_ATTR.GA_NUM
GROUP BY GRAD_ATTR.GA_NUM, GRAD_ATTR.GA_NAME
HAVING COUNT(*) >= ALL (
    SELECT COUNT(*)
    FROM CRS_GA
    GROUP BY GA_NUM
);

--  12. List all GAs and the highest semester they are taught in.
/*
    LEFT OUTER JOIN lists all 12 GAs. A GA that no course teaches shows
    NULL.
*/
SELECT
    GRAD_ATTR.GA_NUM AS "GA",
    GRAD_ATTR.GA_NAME AS "Graduate Attribute",
    MAX(COURSE.CRS_SEMESTER) AS "Highest Semester"
FROM GRAD_ATTR
LEFT OUTER JOIN CRS_GA
ON GRAD_ATTR.GA_NUM = CRS_GA.GA_NUM
LEFT OUTER JOIN COURSE
ON CRS_GA.CRS_CODE = COURSE.CRS_CODE
GROUP BY GRAD_ATTR.GA_NUM, GRAD_ATTR.GA_NAME
ORDER BY GRAD_ATTR.GA_NUM;

--  13. What is the minimum, maximum and average number of textbooks in courses?
--  The FROM subquery counts the textbooks of each course first.
SELECT
    MIN(N_BOOKS) AS "Minimum",
    MAX(N_BOOKS) AS "Maximum",
    AVG(N_BOOKS) AS "Average"
FROM (
    SELECT COURSE.CRS_CODE, COUNT(CRS_BOOK.BOOK_ISBN) AS N_BOOKS
    FROM COURSE
    LEFT OUTER JOIN CRS_BOOK
    ON COURSE.CRS_CODE = CRS_BOOK.CRS_CODE
    GROUP BY COURSE.CRS_CODE
);

--  14. Create a view named DesignInCLO with course codes and nDesign.
/*
    Each LIKE pattern checks for 'design' appearing at least 4, 3, 2 or 1
    times. The highest number in the data is 3.
*/
CREATE VIEW DesignInCLO AS
SELECT
    CRS_CODE,
    CASE
        WHEN LOWER(CRS_DESC) LIKE '%design%design%design%design%' THEN 4
        WHEN LOWER(CRS_DESC) LIKE '%design%design%design%' THEN 3
        WHEN LOWER(CRS_DESC) LIKE '%design%design%' THEN 2
        WHEN LOWER(CRS_DESC) LIKE '%design%' THEN 1
        ELSE 0
    END AS nDesign
FROM COURSE;

SELECT *
FROM DesignInCLO
ORDER BY CRS_CODE;

--  15. List course code, nDesign and whether the course is checked off for 'Design' in GAs.
SELECT
    DesignInCLO.CRS_CODE AS "Course Code",
    DesignInCLO.nDesign,
    CASE
        WHEN DesignInCLO.CRS_CODE IN (
            SELECT CRS_GA.CRS_CODE
            FROM CRS_GA
            JOIN GRAD_ATTR
            ON CRS_GA.GA_NUM = GRAD_ATTR.GA_NUM
            WHERE GRAD_ATTR.GA_NAME = 'Design'
        ) THEN 'yes'
        ELSE 'no'
    END AS "Design GA"
FROM DesignInCLO
ORDER BY DesignInCLO.CRS_CODE;
