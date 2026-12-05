#!/usr/bin/env bash
# One good sheet accepted; eleven planted defects, each refused by the right shape with a non-zero exit.
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=$(dirname "$here"); t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
SHEET=claude-code
mk() { rm -rf "$t/$1"; mkdir -p "$t/$1"; cp "$root/$SHEET/README.md" "$root/$SHEET/sheet.contract.toml" "$t/$1/"; }
mk good; out=$(bash "$here/judge.sh" "$t/good") || { echo "selftest-judge: good sheet refused"; exit 1; }
echo "$out" | grep -q '^WARN' && { echo "selftest-judge: catalogue-derived sheet wrongly warned"; exit 1; }
chk() { # name shape sed-target sed-expr
  mk "$1"; sed -i "$4" "$t/$1/$3"
  rc=0; out=$(bash "$here/judge.sh" "$t/$1" 2>&1) || rc=$?
  [ "$rc" != 0 ] || { echo "selftest-judge: $1 exited 0"; exit 1; }
  echo "$out" | grep -q "^FAIL $2 " || { echo "selftest-judge: $1 not refused by $2"; echo "$out"; exit 1; }
}
chk drop-row   J1 README.md "/^| \`\/hooks\`/d"
chk old-tool   J2 README.md 's/claude 2\.1\.335/claude 2.1.100/'
chk bad-utm    J3 README.md 's/utm_campaign=cheatsheet-claude-code/utm_campaign=other/g'
chk free-word  J5 README.md 's/^# Claude Code cheat sheet/# Free Claude Code cheat sheet/'
chk dead-cite  J6 sheet.contract.toml 's/cite = 7/cite = 99/'
chk no-course   J4 README.md '/coursera.org\/learn/d'
chk dup-course  J4 README.md 's/^Go deeper.*/&\n&/'
chk no-utm      J3 README.md 's/utm_campaign=[A-Za-z0-9._-]*//g'
chk free-promo  J5 README.md 's/^Go deeper in /Free for beginners. Go deeper in /'
chk dup-row     J1 README.md 's/^| `claude --resume`.*/&\n&/'
chk no-date     J2 README.md 's/, 2026-12-03//'
# second fixture: two tools, a header other than "Command", plain key rows (guards against anything hardcoded to the Claude sheet)
SHEET=dbc-start
mk dbc-good; out=$(bash "$here/judge.sh" "$t/dbc-good") || { echo "selftest-judge: dbc-start refused"; exit 1; }
echo "$out" | grep -q '^WARN' || { echo "selftest-judge: readme-derived sheet gave no WARN"; exit 1; }
mk dbc-key-order; sed -i '/name = "cargo"/d; s/^version = "1.100.0"/version = "1.100.0"\nname = "cargo"/' "$t/dbc-key-order/sheet.contract.toml"
bash "$here/judge.sh" "$t/dbc-key-order" >/dev/null || { echo "selftest-judge: version-before-name order wrongly refused"; exit 1; }
chk dbc-date2    J2 sheet.contract.toml '/name = "cargo"/,/checked/s/2026-12-04/2026-11-01/'
chk dbc-no-prov  J0 sheet.contract.toml '/^provenance/d'
chk dbc-bad-prov J0 sheet.contract.toml 's/readme-derived/draft/'
chk dbc-no-check J2 sheet.contract.toml '/name = "cargo"/,/checked/{/checked/d}'
chk dbc-pv-ver   J2 README.md 's/pv 0\.75\.4/pv 0.70.0/'
chk dbc-cargo    J2 README.md 's/ and cargo 1\.100\.0//'
chk dbc-prov-in-tool J0 sheet.contract.toml '/^provenance/d; s/^series = "0.75.x"/&\nprovenance = "verified"/'
chk dbc-extra-row J1 README.md 's/^| `cargo --version`.*/&\n| `cargo extra` | x |/'
mk dbc-fence; sed -i 's/^## Sources/```\n| `fenced cmd` | x |\n```\n&/' "$t/dbc-fence/README.md"
bash "$here/judge.sh" "$t/dbc-fence" >/dev/null || { echo "selftest-judge: fenced table wrongly scraped"; exit 1; }
chk dbc-no-row   J1 README.md '/^| `Tests`/d'
echo "selftest-judge OK (4 good accepted, 20 planted defects refused)"
