# Database design in Oracle

Two relational databases, taken from the first diagram to working SQL: a college course catalogue (14 tables) and a bug tracker (5 tables). There is also a short demo of how an index speeds up a search.

**Built by** Daryl Gonzales (both diagrams, the normalization, the bug tracker tables, catalogue queries 1 to 8, and the tuning demo) and a teammate (the catalogue tables, the sample data and the other queries) for SEP350 at Seneca Polytechnic, October to December 2026.

## Course catalogue

![Diagram of the 14 tables in the course catalogue](course-catalogue/erd.png)

- Turns sample course outlines into tables in third normal form
- Handles courses that need other courses first, and books that several courses share
- Answers 15 questions with joins, grouping, subqueries and two views

## Bug tracker

![Diagram of the five tables in the bug tracker](bug-tracker/erd.png)

- Tracks projects, bugs, developers, who works on what, and comments
- Refuses bad data, such as a project that ends before it starts or a status that isn't on the list

## Query tuning demo

`query-tuning/demo.sql` searches 200,000 rows with and without an index. It also shows why `UPPER()` around a column stops the index from helping, and how a function-based index fixes that.

## Run it

Open Oracle (the free Oracle APEX works) and run the files for each database in this order:

1. `schema.sql` makes the tables
2. `data.sql` adds the sample data
3. `queries.sql` runs the queries

In SQL*Plus or SQL Developer, run `SET DEFINE OFF` first, because one book title has an `&` in it.

## What I'd improve next

- Count a word in a course description with a function, instead of one pattern for each count
- Add students, so the catalogue can show who is enrolled
