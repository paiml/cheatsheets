#!/usr/bin/env bash
# One good sheet accepted; eleven planted defects, each refused by the right shape with a non-zero exit.
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=$(dirname "$here"); t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mk() { rm -rf "$t/$1"; mkdir -p "$t/$1"; cp "$root/claude-code/README.md" "$root/claude-code/sheet.contract.toml" "$t/$1/"; }
mk good; bash "$here/judge.sh" "$t/good" >/dev/null || { echo "selftest-judge: good sheet refused"; exit 1; }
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
echo "selftest-judge OK (1 good accepted, 11 planted defects refused)"
