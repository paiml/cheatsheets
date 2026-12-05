#!/usr/bin/env bash
# gate.sh ROOT : every sheet directory must be complete, citable and indexable.
# Exit 0 = all sheets pass, 1 = at least one rule failed. Rules per sheet:
#   R1 README.md        R2 png + pdf, non-empty      R3 image alt text, 20+ chars
#   R4 course link with utm_source=sheet-page        R5 "ran on <tool> <version>, <YYYY-MM-DD>"
#   R6 no <script>      R7 root README lists the sheet
#   R8 sheet.contract.toml present and non-empty (the judge, scripts/judge.sh, reads it)
set -u
root="${1:-.}"
fail=0; n=0
say() { printf '%s\n' "$*"; }
bad() { say "FAIL $1 $2"; fail=1; }

for d in "$root"/*/; do
  slug=$(basename "$d")
  case "$slug" in scripts|tests|node_modules) continue ;; esac
  n=$((n+1))
  readme="$d/README.md"
  [ -s "$readme" ] || { bad R1 "$slug: README.md missing or empty"; continue; }
  png="$d/$slug-cheat-sheet.png"; pdf="$d/$slug-cheat-sheet.pdf"
  [ -s "$png" ] || bad R2 "$slug: $slug-cheat-sheet.png missing or empty"
  [ -s "$pdf" ] || bad R2 "$slug: $slug-cheat-sheet.pdf missing or empty"
  alt=$(grep -oE '!\[[^]]*\]\([^)]*cheat-sheet\.png\)' "$readme" | head -1 | sed -E 's/^!\[([^]]*)\].*/\1/')
  [ "${#alt}" -ge 20 ] || bad R3 "$slug: image alt text under 20 characters"
  grep -q 'utm_source=sheet-page' "$readme" || bad R4 "$slug: course link lacks utm_source=sheet-page"
  grep -qE 'ran on .+, [0-9]{4}-[0-9]{2}-[0-9]{2}' "$readme" || bad R5 "$slug: no 'ran on <tool version>, <date>' line"
  grep -rqi '<script' "$d" 2>/dev/null && bad R6 "$slug: <script> found"
  grep -q "]($slug/)" "$root/README.md" || bad R7 "$slug: not listed in root README"
  { [ -f "$d/sheet.contract.toml" ] && [ -s "$d/sheet.contract.toml" ] && grep -Eq '^\[contract\][[:space:]]*(#.*)?$' "$d/sheet.contract.toml" && grep -Eq '^\[\[tool\]\][[:space:]]*(#.*)?$' "$d/sheet.contract.toml"; } || bad R8 "$slug: sheet.contract.toml missing, not a file, empty, or lacks [contract] and [[tool]]"
done

say "sheets checked: $n"
[ "$fail" -eq 0 ] && say "VERDICT: PASS" || say "VERDICT: FAIL"
exit "$fail"
