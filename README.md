# cheatsheets

One verified cheat sheet per course from Pragmatic AI Labs. Every command run on a named tool version.

## Sheets

None yet. The first daily sheet lands 2026-12-14.

## Layout

Each sheet is one directory, `<course-slug>/`:

- `README.md`: the sheet as text, with the image, alt text, a "ran on <tool version>, <date>" line, and the course link
- `<course-slug>-cheat-sheet.png` and `<course-slug>-cheat-sheet.pdf`

`scripts/gate.sh` refuses a sheet that is incomplete. CI runs it on every pull request.
