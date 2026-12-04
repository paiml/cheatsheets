#!/usr/bin/env bash
# facts.sh SHEET_DIR : print facts about one sheet as JSONL on stdout. No verdicts here.
# The facts are the stable interface: the interim judge (scripts/judge.sh) and the pv shapes read the same lines.
set -eu
d="${1%/}"; slug=$(basename "$d")
c="$d/sheet.contract.toml"; r="$d/README.md"
esc() { sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }
emit() { printf '%s\n' "$1"; }
row() { emit "{\"sheet\":\"$slug\",\"fact\":\"row\",\"in\":\"$1\",\"code\":\"$(printf '%s' "$2" | esc)\"}"; }

# ---- contract side
cid=$(sed -n 's/^id *= *"\(.*\)"/\1/p' "$c" | head -1)
ctool=$(sed -n '/^\[tool\]/,/^\[\[/p' "$c" | sed -n 's/^version *= *"\(.*\)"/\1/p' | head -1)
cdate=$(sed -n '/^\[tool\]/,/^\[\[/p' "$c" | sed -n 's/^checked *= *"\(.*\)"/\1/p' | head -1)
emit "{\"sheet\":\"$slug\",\"fact\":\"tool\",\"in\":\"contract\",\"version\":\"$ctool\",\"date\":\"$cdate\",\"id\":\"$cid\"}"
prefix=""
while IFS= read -r line; do
  case "$line" in
    "[[group]]"*) prefix="" ;;
    prefix*) prefix=$(printf '%s' "$line" | sed -e 's/^prefix *= *"\(.*\)"/\1/' -e 's/ *<mode>$//') ;;
    *"keys = ["*) k=$(printf '%s' "$line" | sed -e 's/.*keys = \[\(.*\)\].*/\1/' -e 's/"//g' -e 's/, */ /g'); row contract "$k" ;;
    *"chips = {"*) for cc in $(printf '%s' "$line" | sed -e 's/.*codes = \[\(.*\)\].*/\1/' -e 's/"//g' -e 's/,/ /g'); do row contract "$cc"; done ;;
    *"{ code = "*)
      code=$(printf '%s' "$line" | sed -e "s/^ *{ code = [\"']//" -e "s/[\"'], .*//")
      if printf '%s' "$line" | grep -q 'value = true' && [ -n "$prefix" ]; then code="$prefix $code"; fi
      row contract "$code" ;;
  esac
done < <(sed -n '/^\[\[group\]\]/,$p' "$c")

# ---- README side: tables, first cell. Backtick spans are codes; a plain cell is a key row.
sed 's/\\|/\x01/g' "$r" | awk -F'|' '
  /^\|[-| ]+\|$/ {next}
  /^\|/ { cell=$2; gsub(/^ +| +$/,"",cell); if (cell=="Command"||cell=="Keys") next; print cell }' |
while IFS= read -r cell; do
  case "$cell" in
    *'`'*) printf '%s' "$cell" | grep -o '`[^`]*`' | tr -d '`' | while IFS= read -r span; do row readme "$(printf '%s' "$span" | tr '\001' '|')"; done ;;
    *) row readme "$cell" ;;
  esac
done
rtool=$(sed -n 's/.*ran on \([^,]*\), \([0-9-]*\).*/\1/p' "$r" | head -1 | sed 's/^claude //')
rdate=$(sed -n 's/.*ran on [^,]*, \([0-9-]*\).*/\1/p' "$r" | head -1)
emit "{\"sheet\":\"$slug\",\"fact\":\"tool\",\"in\":\"readme\",\"version\":\"$rtool\",\"date\":\"$rdate\"}"

# ---- links, campaign, words, sources
for m in $(grep -o 'utm_campaign=[A-Za-z0-9._-]*' "$r" | sort -u | sed 's/utm_campaign=//'); do emit "{\"sheet\":\"$slug\",\"fact\":\"campaign\",\"value\":\"$m\"}"; done
n=$(grep -o 'coursera.org/learn/[A-Za-z0-9_-]*' "$r" | sort -u | wc -l | tr -d ' '); emit "{\"sheet\":\"$slug\",\"fact\":\"course_links\",\"count\":$n}"
for w in free beginner; do
  if grep -qiw "$w" <(sed '/^## Sources/,$d' "$r" | grep -v '^!\['); then emit "{\"sheet\":\"$slug\",\"fact\":\"banned_word\",\"word\":\"$w\"}"; fi
done
for n in $(grep -o 'cite = [0-9]*' "$c" | sed 's/cite = //' | sort -un); do emit "{\"sheet\":\"$slug\",\"fact\":\"cite\",\"n\":$n}"; done
ns=$(sed -n '/^## Sources/,$p' "$r" | grep -o 'https://[^) ]*' | sort -u | wc -l | tr -d ' '); emit "{\"sheet\":\"$slug\",\"fact\":\"source_urls\",\"count\":$ns}"
