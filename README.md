# cheatsheets

One verified cheat sheet per course from Pragmatic AI Labs. Every command run on a named tool version.

## Sheets

- [Claude Code: install, permissions, memory, skills and keys](claude-code/): from the course Claude From Zero.
- [Claude Code recap: resume, permissions, in-session commands, memory](claude-code-recap/): the recap for Claude From Zero.
- [Design by Provable Contracts start: check the tools first](dbc-start/): the start for the course Design by Provable Contracts.
- [Design by Provable Contracts recap: ladder, generate, check](dbc-recap/): the recap for Design by Provable Contracts.
- [Databricks SQL: Delta Lake tables, MERGE and time travel](databricks-lakehouse-fundamentals/): from the course Databricks Lakehouse Fundamentals.
- [Delta Live Tables: bronze, silver and gold with Spark Declarative Pipelines](data-engineering-with-delta-lake-on-databricks/): from the course Data Engineering with Delta Lake on Databricks.

One new sheet a week.

## Layout

Each sheet is one directory, `<course-slug>/`:

- `README.md`: the sheet as text, with the image, alt text, a "ran on <tool version>, <date>" line, and the course link
- `<course-slug>-cheat-sheet.png` and `<course-slug>-cheat-sheet.pdf`

`scripts/gate.sh` refuses a sheet that is incomplete. CI runs it on every pull request.
