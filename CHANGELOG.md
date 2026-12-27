# Portfolio preparation

## 27 December 2026

The original coursework is preserved separately at revision `de9f5d5`. This edition uses my post-exam corrections where available. Later AI-assisted editing covered selection, English task summaries, targeted SQL fixes and validation. The exam dates come from the papers.

- Selected four exams and 18 practice files. Removed submission headers, duplicate definitions and study reminders. Kept repeat attempts and marked unfinished work.
- Restored the requested column order in SQL 1 and included customers with a single order line in SQL 2. In SQL 3, both reads return full part records and both updates roll back. The timing comments describe the original experiment.
- Corrected practice queries involving foreign keys, missing matches, offer versus company filters, ordering and the supplier join in regional totals. Fixed trigger references and checks for missing employment details, journal articles and out-of-order conference dates.

### Checks

Ran each file separately with PostgreSQL and psql 14.25 using `-X -v ON_ERROR_STOP=1`. The exams specify `tpch-keys.sql`. Validation used the available `2022.sql` order dump. Loading into empty databases skipped cleanup statements, ownership and grant commands, and unused PostGIS setup.

Nine original files stopped early, including one intentional foreign key violation. All executable sections in the selection ran successfully. Review 3 is entirely commented out. Additional checks covered the single-line tax case, return quantities, customer counts, sales totals after refresh, trigger updates and conditional deletion. These checks cover selected cases and do not establish correctness for all inputs.

Two practice results differ from the figures in the course materials.

- [Test 1, 2025, task 5](practice/Test1/2025.sql) returned zero articles without authors. All 19,138 article IDs in the available data have an author link. The paper lists 232 unmatched articles.
- [Test 2, 2023, task 1](practice/Test2/2023.sql) returned 1,457 distinct skills. The saved notes list 1,456.
