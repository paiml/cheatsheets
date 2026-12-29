# Delta Live Tables cheat sheet: bronze, silver and gold with Spark Declarative Pipelines

![Delta Live Tables cheat sheet from Pragmatic AI Labs: install Spark Declarative Pipelines, declare bronze, silver and gold tables in SQL, then dry-run, run and read the result.](data-engineering-with-delta-lake-on-databricks-cheat-sheet.png)

One small pipeline, nine rows. Run them from top to bottom, starting in one empty folder.

Delta Live Tables (DLT) is the old name. Databricks now calls it Lakeflow pipelines, and Apache Spark has its own open-source version, Spark Declarative Pipelines. This sheet runs the open-source one on your machine.

Download: [PDF](data-engineering-with-delta-lake-on-databricks-cheat-sheet.pdf) · [PNG](data-engineering-with-delta-lake-on-databricks-cheat-sheet.png)

## Set up a project
Type these in a Linux shell, inside a Python virtual environment, with Java installed. The sheet was run with Python 3.13 and Java 21. No Databricks account.

| Command | What it does |
|---|---|
| `pip install "pyspark[pipelines]==4.3.0" "pandas<3"` | installs Spark with the pipelines tool |
| `spark-pipelines init --name shop && cd shop` | makes a project folder with two small examples, and enters it |
| `spark-sql -e "CREATE TABLE landing USING csv AS SELECT * FROM VALUES (1,10,12.5),(2,20,30.0),(3,10,-1.0) AS t(id,store,amount)"` | makes the raw data: three orders, one with a bad amount |

## Declare the three layers
Save these three statements in one file, `transformations/shop.sql`, inside the shop folder.

| Statement | What it does |
|---|---|
| `CREATE STREAMING TABLE bronze AS SELECT *, current_timestamp() AS loaded_at FROM STREAM landing;` | bronze: raw rows as they came; each run adds only the new ones |
| `CREATE MATERIALIZED VIEW silver AS SELECT id, store, amount FROM bronze WHERE amount > 0;` | silver: clean rows; the bad amount is left out |
| `CREATE MATERIALIZED VIEW gold AS SELECT store, count(*) AS orders, sum(amount) AS revenue FROM silver GROUP BY store;` | gold: one row per store, ready for a report |

## Check, run, read
Back in your shell, inside the shop folder. You do not give the order of the tables; Spark works it out.

| Command | What it does |
|---|---|
| `spark-pipelines dry-run --conf spark.sql.catalogImplementation=hive` | checks the pipeline and writes no tables |
| `spark-pipelines run --conf spark.sql.catalogImplementation=hive` | builds bronze, then silver, then gold; the hive setting lets it find landing and keeps the new tables |
| `spark-sql -e "SELECT * FROM gold ORDER BY store"` | store 10 has 1 order, 12.5; store 20 has 1 order, 30.0 |

What you will see:
- "Run is COMPLETED." means it worked. A dry run prints it too.
- "Failed to set spark.sql.catalogImplementation" is only a warning here; the setting does work. Without it, this pipeline fails, because it cannot find the landing table.
- A "Session was closed" error may come after "Run is COMPLETED."; the tables are still built.
- The two example tables are built as well. The last row prints values without column names.

## What is different on Databricks
- On your machine these tables are Parquet files, not Delta tables.
- The course also uses expectations (data quality rules) and Auto Loader. They are not on this sheet, because it holds only what ran without a Databricks workspace.

## Sources
1. Commands ran on pyspark 4.3.0, 2026-12-29, with Python 3.13 and Java 21 on Linux. They were not run in a Databricks workspace.
2. Docs: [Spark Declarative Pipelines programming guide](https://spark.apache.org/docs/4.3.0/declarative-pipelines-programming-guide.html)
3. Docs: [What happened to Delta Live Tables](https://docs.databricks.com/aws/en/ldp/concepts/where-is-dlt)

## From the course
Go deeper in [Data Engineering with Delta Lake on Databricks on Coursera](https://www.coursera.org/learn/data-engineering-with-delta-lake-on-databricks?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-data-engineering-with-delta-lake-on-databricks).

More from Pragmatic AI Labs: [newsletter](https://ds500.paiml.com/mailing?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-data-engineering-with-delta-lake-on-databricks).
