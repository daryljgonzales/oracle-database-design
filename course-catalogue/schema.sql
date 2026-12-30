-- Course catalogue: the 14 tables. Run this first.

/*
    PROFESSOR TABLE
    Assumption:
        - Each professor gets a PROF_ID because two professors could share a name.
*/
CREATE TABLE PROFESSOR (
    PROF_ID             NUMBER(4)       PRIMARY KEY,
    PROF_FNAME          VARCHAR2(30)    NOT NULL,
    PROF_LNAME          VARCHAR2(30)    NOT NULL
);

/*
    COURSE TABLE
    Assumptions:
        - CRS_DESC is nullable because a new course may not have a description yet.
        - CRS_SEMESTER is limited to 1-8 because those are the semesters in the program.
        - CRS_NUM_WEEKS defaults to 14 because every sample course runs for 14 weeks.
        - CRS_DEV_PROF_ID is the professor who developed the course. Every course
        must have one.
*/
CREATE TABLE COURSE (
    CRS_CODE            VARCHAR2(6)     PRIMARY KEY,
    CRS_NAME            VARCHAR2(60)    NOT NULL,
    CRS_DESC            VARCHAR2(1000),
    CRS_SEMESTER        NUMBER(1)       NOT NULL            CHECK (CRS_SEMESTER BETWEEN 1 AND 8),
    CRS_HRS_WK          NUMBER(2)       NOT NULL            CHECK (CRS_HRS_WK > 0),
    CRS_NUM_WEEKS       NUMBER(2)       DEFAULT 14          NOT NULL,
    CRS_DEV_PROF_ID     NUMBER(4)       NOT NULL            REFERENCES PROFESSOR (PROF_ID)
);

/*
    CRS_PREREQ TABLE
        - Bridge (composite) entity between COURSE and itself (recursive M:N)
        - Both columns point to CRS_CODE in COURSE, so a prerequisite must be
        an existing course.
    Assumption:
        - A course can't be its own prerequisite.
*/
CREATE TABLE CRS_PREREQ (
    CRS_CODE            VARCHAR2(6)     NOT NULL            REFERENCES COURSE (CRS_CODE),
    PREREQ_CODE         VARCHAR2(6)     NOT NULL            REFERENCES COURSE (CRS_CODE),
    CONSTRAINT CRS_PREREQ_PK PRIMARY KEY (CRS_CODE, PREREQ_CODE),
    CONSTRAINT CRS_PREREQ_CK CHECK (CRS_CODE <> PREREQ_CODE)
);

/*
    METHOD TABLE
    Assumption:
        - METHOD_NAME is UNIQUE so the same method isn't stored twice.
*/
CREATE TABLE METHOD (
    METHOD_ID           NUMBER(2)       PRIMARY KEY,
    METHOD_NAME         VARCHAR2(20)    NOT NULL            UNIQUE
);

/*
    CRS_METHOD TABLE
        - Bridge (composite) entity between COURSE and METHOD
*/
CREATE TABLE CRS_METHOD (
    CRS_CODE            VARCHAR2(6)     NOT NULL            REFERENCES COURSE (CRS_CODE),
    METHOD_ID           NUMBER(2)       NOT NULL            REFERENCES METHOD (METHOD_ID),
    CONSTRAINT CRS_METHOD_PK PRIMARY KEY (CRS_CODE, METHOD_ID)
);

/*
    BOOK TABLE
    Assumptions:
        - BOOK_ISBN is stored as text without dashes because an ISBN is a code,
        not a number we do math on.
        - BOOK_PUBLISHER, BOOK_EDITION and BOOK_YEAR are nullable because not
        every textbook in the samples lists them.
*/
CREATE TABLE BOOK (
    BOOK_ISBN           VARCHAR2(13)    PRIMARY KEY,
    BOOK_NAME           VARCHAR2(100)   NOT NULL,
    BOOK_PUBLISHER      VARCHAR2(50),
    BOOK_EDITION        NUMBER(2),
    BOOK_YEAR           NUMBER(4)
);

/*
    CRS_BOOK TABLE
        - Bridge (composite) entity between COURSE and BOOK
*/
CREATE TABLE CRS_BOOK (
    CRS_CODE            VARCHAR2(6)     NOT NULL            REFERENCES COURSE (CRS_CODE),
    BOOK_ISBN           VARCHAR2(13)    NOT NULL            REFERENCES BOOK (BOOK_ISBN),
    CONSTRAINT CRS_BOOK_PK PRIMARY KEY (CRS_CODE, BOOK_ISBN)
);

/*
    AUTHOR TABLE
    Assumption:
        - AUTH_FNAME is nullable in case an author is only known by last name.
*/
CREATE TABLE AUTHOR (
    AUTH_ID             NUMBER(4)       PRIMARY KEY,
    AUTH_FNAME          VARCHAR2(30),
    AUTH_LNAME          VARCHAR2(30)    NOT NULL
);

/*
    BOOK_AUTH TABLE
        - Bridge (composite) entity between BOOK and AUTHOR
*/
CREATE TABLE BOOK_AUTH (
    BOOK_ISBN           VARCHAR2(13)    NOT NULL            REFERENCES BOOK (BOOK_ISBN),
    AUTH_ID             NUMBER(4)       NOT NULL            REFERENCES AUTHOR (AUTH_ID),
    CONSTRAINT BOOK_AUTH_PK PRIMARY KEY (BOOK_ISBN, AUTH_ID)
);

/*
    GRAD_ATTR TABLE
    Assumptions:
        - GA_NUM is limited to 1-12 because there are 12 graduate attributes.
        - GA_NAME is UNIQUE so the same graduate attribute isn't stored twice.
*/
CREATE TABLE GRAD_ATTR (
    GA_NUM              NUMBER(2)       PRIMARY KEY         CHECK (GA_NUM BETWEEN 1 AND 12),
    GA_NAME             VARCHAR2(50)    NOT NULL            UNIQUE
);

/*
    CRS_GA TABLE
        - Bridge (composite) entity between COURSE and GRAD_ATTR
*/
CREATE TABLE CRS_GA (
    CRS_CODE            VARCHAR2(6)     NOT NULL            REFERENCES COURSE (CRS_CODE),
    GA_NUM              NUMBER(2)       NOT NULL            REFERENCES GRAD_ATTR (GA_NUM),
    CONSTRAINT CRS_GA_PK PRIMARY KEY (CRS_CODE, GA_NUM)
);

/*
    TERM TABLE
    Assumption:
        - TERM_SEASON is limited to the listed values to avoid typos.
*/
CREATE TABLE TERM (
    TERM_ID             NUMBER(4)       PRIMARY KEY,
    TERM_SEASON         VARCHAR2(6)     NOT NULL            CHECK (TERM_SEASON IN ('Winter', 'Summer', 'Fall')),
    TERM_YEAR           NUMBER(4)       NOT NULL
);

/*
    SECTION TABLE
        - Bridge (composite) entity between COURSE and TERM
    Assumption:
        - SECT_CODE is the section group (NAA, NBB). The full section code is
        CRS_CODE + SECT_CODE + TERM_ID (e.g., SEP350_NAA_2257).
*/
CREATE TABLE SECTION (
    CRS_CODE            VARCHAR2(6)     NOT NULL            REFERENCES COURSE (CRS_CODE),
    SECT_CODE           VARCHAR2(3)     NOT NULL,
    TERM_ID             NUMBER(4)       NOT NULL            REFERENCES TERM (TERM_ID),
    CONSTRAINT SECTION_PK PRIMARY KEY (CRS_CODE, SECT_CODE, TERM_ID)
);

/*
    SECT_PROF TABLE
        - Bridge (composite) entity between SECTION and PROFESSOR
        - SECTION has a 3-column PK, so the FK to SECTION also uses 3 columns.
*/
CREATE TABLE SECT_PROF (
    CRS_CODE            VARCHAR2(6)     NOT NULL,
    SECT_CODE           VARCHAR2(3)     NOT NULL,
    TERM_ID             NUMBER(4)       NOT NULL,
    PROF_ID             NUMBER(4)       NOT NULL            REFERENCES PROFESSOR (PROF_ID),
    CONSTRAINT SECT_PROF_PK PRIMARY KEY (CRS_CODE, SECT_CODE, TERM_ID, PROF_ID),
    CONSTRAINT SECT_PROF_SECTION_FK FOREIGN KEY (CRS_CODE, SECT_CODE, TERM_ID)
        REFERENCES SECTION (CRS_CODE, SECT_CODE, TERM_ID)
);

COMMIT;
