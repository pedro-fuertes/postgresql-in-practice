# Bazy Danych · SQL and PL/pgSQL at the University of Wrocław

In *Bazy Danych* (Databases) at the University of Wrocław (UWr), I studied relational theory and put it into practice each week using PostgreSQL. I prepared for four SQL exams by solving past papers, often without online help. After each exam, I revisited my mistakes and tested my corrections.

## What I learned

- **Relational design and integrity.** I learned to decide what one row represents. A [return](exams/01.sql) belongs to a specific order line, so I used the order number and line number together as a primary key and a foreign key. I also tested [cascading updates and restricted deletes](practice/Test4/2022.sql).
- **Query logic.** I used joins, `EXCEPT` and correlated subqueries to [find orders where every line was open and identify orders with exactly one late supplier](exams/04.sql). I learned how placing a filter in `ON` instead of `WHERE` can keep customers with no qualifying purchases in a report.
- **Dates, text and missing data.** I [calculated publication delays and extracted faculty codes from article IDs](practice/Test1/2025.sql). I used `IS NULL` to find missing relationships and `COALESCE` to [report zero stock](practice/Test2/2022.sql) for parts without a matching supplier in a region.
- **Aggregation and analysis.** I grouped data at the order, customer and country levels, calculated [inventory values and lower medians](exams/02.sql), and used a [window function](practice/Test2/2025.sql) to compare each researcher’s publication count with their unit’s average.
- **Recursive queries.** I used a view and a recursive CTE to [trace connections between suppliers](practice/Test3/2022-1.sql). I followed links in both directions and used `UNION` to avoid revisiting suppliers in a cycle.
- **Transactions and PL/pgSQL.** I wrote triggers to [maintain job counts by skill and city](practice/Test3/2024-1.sql) as employers added, renamed or removed required skills. I also tested how to [keep author records current](practice/Test3/2025-1.sql) when conference papers arrive out of order, using transactions to roll back test changes.
- **Performance and data freshness.** I compared [a materialized view and a trigger-maintained table](exams/03.sql) using `EXPLAIN ANALYZE` and `psql` timing. I measured reads, updates and refreshes to see how quickly readers could get up-to-date sales totals.

## Exams

| Date | File | Problem |
| --- | --- | --- |
| 16 April 2026 | [SQL 1](exams/01.sql) | Identify parts supplied across countries and model returns against individual order lines. |
| 23 April 2026 | [SQL 2](exams/02.sql) | Calculate tax and inventory totals, count urgent orders and find the lower median order price. |
| 30 April 2026 | [SQL 3](exams/03.sql) | Compare a materialized view with a trigger that updates sales totals as items are finalized. |
| 21 May 2026 | [SQL 4](exams/04.sql) | Find the only late supplier on an order and calculate lifetime value for every customer. |

## Practice papers

Years refer to the papers I used for practice. Where I tried a paper twice, both attempts are included.

| Set | Focus | Files |
| --- | --- | --- |
| Test 1 | Joins, set operations, dates and foreign keys | [2022](practice/Test1/2022.sql) · [2023](practice/Test1/2023.sql) · [2024](practice/Test1/2024.sql) · [2025](practice/Test1/2025.sql) |
| Test 2 | Aggregation, CTEs and window functions | [2022](practice/Test2/2022.sql) · [2023](practice/Test2/2023.sql) · [2024](practice/Test2/2024.sql) · [2025](practice/Test2/2025.sql) |
| Test 3 | Recursive queries, triggers and materialized views | 2022 [first](practice/Test3/2022-1.sql) / [second](practice/Test3/2022-2.sql) · 2024 [first](practice/Test3/2024-1.sql) / [second](practice/Test3/2024-2.sql) · 2025 [first](practice/Test3/2025-1.sql) / [second](practice/Test3/2025-2.sql) |
| Test 4 | Conditional deletes, ties, regional totals and revision | [2022](practice/Test4/2022.sql) · [Review 1](practice/Test4/spr1.sql) · [Review 2](practice/Test4/spr2.sql) · [Review 3](practice/Test4/spr3.sql) |

Each task starts with a short English summary. Three summaries are marked as inferred where the question was missing. Four incomplete attempts remain as comments in Test 2 (2023–2025) and Review 3. My [earlier solution to the Review 3 exercise](practice/Test3/2022-1.sql) includes the order-blocking trigger.

## Running a file

Use PostgreSQL and the `psql` client. The university datasets are separate from this collection. Start each file with a **fresh, disposable copy** of the matching database. Several exercises create tables, install triggers or change and delete rows.

| Files | Data used for validation |
| --- | --- |
| Exams, 2022 papers, Test 1 from 2023 and all reviews | TPC-H order data with 20,000 parts and 15,000 customers |
| Test 2 from 2023 | Job offers with company branches |
| 2024 papers | Job offers with employment details |
| 2025 papers | Articles, authors, journals and conferences |

For example, with the order dataset already loaded in a local database named `exam_copy`, run this from the collection directory.

```sh
psql -X -v ON_ERROR_STOP=1 -d exam_copy -f exams/04.sql
psql -X -d exam_copy -c 'SELECT count(*), count(DISTINCT clv_custkey) FROM CustomerLifetimeValue'
```

Both counts should be 15,000 on the course data. See the [preparation notes](CHANGELOG.md) for the tested version, corrections and differences between datasets.
