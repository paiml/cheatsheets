#!/usr/bin/env bash
# One good sheet accepted; five planted defects, one per shape J1..J5/J6, each refused by the right shape.
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=$(dirname "$here"); t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mk() { rm -rf "$t/$1"; mkdir -p "$t/$1"; cp "$root/claude-code/README.md" "$root/claude-code/sheet.contract.toml" "$t/$1/"; }
mk good; bash "$here/judge.sh" "$t/good" >/dev/null || { echo "selftest-judge: good sheet refused"; exit 1; }
chk() { # name shape sed-target sed-expr
  mk "$1"; sed -i "$4" "$t/$1/$3"
  out=$(bash "$here/judge.sh" "$t/$1" 2>&1 || true)
  echo "$out" | grep -q "^FAIL $2 " || { echo "selftest-judge: $1 not refused by $2"; echo "$out"; exit 1; }
}
chk drop-row   J1 README.md "/^| \`\/hooks\`/d"
chk old-tool   J2 README.md 's/claude 2\.1\.335/claude 2.1.100/'
chk bad-utm    J3 README.md 's/utm_campaign=cheatsheet-claude-code/utm_campaign=other/g'
chk free-word  J5 README.md 's/^# Claude Code cheat sheet/# Free Claude Code cheat sheet/'
chk dead-cite  J6 sheet.contract.toml 's/cite = 7/cite = 99/'
echo "selftest-judge OK (1 good accepted, 5 planted defects refused)"
