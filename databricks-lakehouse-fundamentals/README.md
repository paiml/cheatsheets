# Databricks SQL cheat sheet: Delta Lake tables, MERGE and time travel

![Databricks SQL cheat sheet from Pragmatic AI Labs: start Spark with Delta Lake, create a table, insert, update, MERGE, group, then read the history and an old version.](databricks-lakehouse-fundamentals-cheat-sheet.png)

One table, nine commands. Run them from top to bottom in one empty folder; each row uses the table the rows above it made.
Download: [PDF](databricks-lakehouse-fundamentals-cheat-sheet.pdf) · [PNG](databricks-lakehouse-fundamentals-cheat-sheet.png)

## Start on your own machine
Type these in a Linux shell, inside a Python virtual environment. The sheet was run with Python 3.13 and Java 21. No Databricks account. If the first start says a package is "not found", wait a minute and run it again: the package server may be limiting your network.

| Command | What it does |
|---|---|
| `pip install delta-spark==4.5.0` | installs Delta Lake and a matching PySpark |
| `spark-sql --packages io.delta:delta-spark_4.3_2.13:4.5.0 --conf spark.sql.extensions=io.delta.sql.DeltaSparkSessionExtension --conf spark.sql.catalog.spark_catalog=org.apache.spark.sql.delta.catalog.DeltaCatalog` | opens a SQL prompt with Delta Lake on; the first start downloads packages |

## Build a table
Type these at the `spark-sql` prompt.

| Command | What it does |
|---|---|
| `CREATE TABLE trips (id INT, zip STRING, fare DOUBLE) USING DELTA;` | makes an empty Delta table (version 0) |
| `INSERT INTO trips VALUES (1,'10001',12.5),(2,'10002',30.0);` | adds two rows (version 1) |

## Change and query it
| Command | What it does |
|---|---|
| `UPDATE trips SET fare = 15.0 WHERE id = 1;` | changes the rows that match (version 2) |
| `MERGE INTO trips t USING (SELECT 2 id, '10002' zip, 28.0 fare UNION ALL SELECT 3,'10001',9.0) s ON t.id = s.id WHEN MATCHED THEN UPDATE SET * WHEN NOT MATCHED THEN INSERT *;` | updates trip 2 and adds trip 3 in one step (version 3) |
| `SELECT zip, count(*) AS trips, avg(fare) AS avg_fare FROM trips GROUP BY zip ORDER BY zip;` | trips and average fare per zip: 10001 has 2 at 12.0, 10002 has 1 at 28.0 |

## Look back
| Command | What it does |
|---|---|
| `DESCRIBE HISTORY trips;` | lists every version, newest first |
| `SELECT * FROM trips VERSION AS OF 1;` | reads the table as it was after the insert |

## Sources
1. Commands ran on pyspark 4.3.0 and delta-spark 4.5.0, 2026-12-22, with Python 3.13 and Java 21 on Linux. They were not run in a Databricks workspace.
2. Docs: [Delta Lake quick start](https://docs.delta.io/quick-start/)
3. Docs: [Databricks Delta Lake tutorial](https://docs.databricks.com/aws/en/delta/tutorial) · [MERGE INTO](https://docs.databricks.com/aws/en/sql/language-manual/delta-merge-into) · [DESCRIBE HISTORY](https://docs.databricks.com/aws/en/sql/language-manual/delta-describe-history)

## From the course
Go deeper in [Databricks Lakehouse Fundamentals on Coursera](https://www.coursera.org/learn/databricks-lakehouse-fundamentals?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-databricks-lakehouse-fundamentals).
More from Pragmatic AI Labs: [newsletter](https://ds500.paiml.com/mailing?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-databricks-lakehouse-fundamentals).
