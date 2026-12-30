-- Bug tracker: the five tables. Run this first.

/*
    PROJECT TABLE
    Assumption:
        - there could be newly created projects in the table
        - PROJ_DESC, PROJ_START_DATE and PROJ_END_DATE are nullable because
        a new project may not have them yet.
*/

CREATE TABLE PROJECT (
    PROJ_ID             NUMBER(6)       PRIMARY KEY,
    PROJ_NAME           VARCHAR2(100)   NOT NULL,
    PROJ_DESC           VARCHAR2(255),
    PROJ_START_DATE     DATE,
    PROJ_END_DATE       DATE,
    CONSTRAINT PROJ_DATES_CK CHECK(PROJ_END_DATE >= PROJ_START_DATE)
);

/*
    BUG TABLE
    Assumptions:
        - BUG_STATUS defaults to 'Open' because every new bug should start open
        - BUG_STATUS and BUG_PRIORITY are limited to the listed values to avoid typos
        - BUG_REPORTED_DATE defaults to the day the bug is added (SYSDATE)
        - BUG_DESC is optional because the title alone could identify the bug
*/

CREATE TABLE BUG (
    BUG_ID              NUMBER(6)       PRIMARY KEY,
    BUG_TITLE           VARCHAR2(100)   NOT NULL,
    BUG_DESC            VARCHAR2(255),
    BUG_STATUS          VARCHAR2(20)    DEFAULT 'Open'      NOT NULL
                        CHECK (BUG_STATUS IN ('Open', 'In Progress', 'Resolved', 'Closed')),
    BUG_PRIORITY        VARCHAR2(10)    NOT NULL            CHECK (BUG_PRIORITY IN ('Low', 'Medium', 'High', 'Critical')),
    BUG_REPORTED_DATE   DATE            DEFAULT SYSDATE     NOT NULL,
    PROJ_ID             NUMBER(6)       NOT NULL            REFERENCES PROJECT (PROJ_ID)
);

/*
    DEVELOPER TABLE
    Assumptions:
        - DEV_EMAIL is UNIQUE because no two developers should share an email
        - A dev may have no assignments or comments
*/

CREATE TABLE DEVELOPER (
    DEV_ID              NUMBER(6)       PRIMARY KEY,
    DEV_FNAME           VARCHAR2(30)    NOT NULL,
    DEV_LNAME           VARCHAR2(30)    NOT NULL,
    DEV_EMAIL           VARCHAR2(100)   NOT NULL            UNIQUE,
    DEV_ROLE            VARCHAR2(30)    NOT NULL
);

/*
    ASSIGNMENT TABLE
        - Bridge (composite) entity between DEVELOPER and BUG
    Assumption:
        - ASSIGN_DATE defaults to the date the assignment is added.
*/
CREATE TABLE ASSIGNMENT (
    BUG_ID              NUMBER(6)       NOT NULL            REFERENCES BUG (BUG_ID),
    DEV_ID              NUMBER(6)       NOT NULL            REFERENCES DEVELOPER (DEV_ID),
    ASSIGN_DATE         DATE            DEFAULT SYSDATE     NOT NULL,
    CONSTRAINT ASSIGNMENT_PK PRIMARY KEY (BUG_ID, DEV_ID)
);

/*
    COMMENT TABLE
        - COMMENT is in quotation marks because COMMENT is a reserved word in Oracle.
        - The same developer can comment on the same bug more than once, so (BUG_ID,
        DEV_ID) can't be the PK.
    Assumption:
        - Every comment must belong to one bug and one developer
*/
CREATE TABLE "COMMENT" (
    COMMENT_ID          NUMBER(6)       PRIMARY KEY,
    COMMENT_CONTENT     VARCHAR2(500)   NOT NULL,
    COMMENT_DATE        DATE            DEFAULT SYSDATE     NOT NULL,
    BUG_ID              NUMBER(6)       NOT NULL            REFERENCES BUG (BUG_ID),
    DEV_ID              NUMBER(6)       NOT NULL            REFERENCES DEVELOPER (DEV_ID)
);

COMMIT;
