#!/usr/bin/env bash
# facts.sh SHEET_DIR : print facts about one sheet as JSONL on stdout. No verdicts here.
# The facts are the stable interface: the interim judge (scripts/judge.sh) and the pv shapes read the same lines.
set -euo pipefail
d="${1%/}"; slug=$(basename "$d")
c="$d/sheet.contract.toml"; r="$d/README.md"
esc() { sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }
emit() { printf '%s\n' "$1"; }
row() { emit "{\"sheet\":\"$slug\",\"fact\":\"row\",\"in\":\"$1\",\"code\":\"$(printf '%s' "$2" | esc)\"}"; }

# ---- contract side
cid=$(sed -n 's/^id *= *"\(.*\)"/\1/p' "$c" | head -1)
ctool=$(awk '/^\[\[tool\]\]/{ti=1;next} /^\[/{ti=0} ti&&/^name *=/{n=$0;sub(/^name *= *"/,"",n);sub(/"$/,"",n)} ti&&/^version *=/{v=$0;sub(/^version *= *"/,"",v);sub(/"$/,"",v);out=out (out?" and ":"") n " " v} END{print out}' "$c")
cdate=$(awk '/^\[\[tool\]\]/{ti=1;next} /^\[/{ti=0} ti&&/^checked *=/&&!d{d=$0;sub(/^checked *= *"/,"",d);sub(/"$/,"",d);print d}' "$c")
prov=$(sed -n 's/^provenance *= *"\(.*\)"/\1/p' "$c" | head -1)
emit "{\"sheet\":\"$slug\",\"fact\":\"tool\",\"in\":\"contract\",\"version\":\"$ctool\",\"date\":\"$cdate\",\"id\":\"$cid\",\"provenance\":\"$prov\"}"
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
  /^\|/ { first=!intable; intable=1; if ($0 ~ /^\|[: |-]+\|$/) next; if (first) next; cell=$2; gsub(/^ +| +$/,"",cell); print cell; next }
  { intable=0 }' |
while IFS= read -r cell; do
  case "$cell" in
    *'`'*) printf '%s' "$cell" | grep -o '`[^`]*`' | tr -d '`' | while IFS= read -r span; do row readme "$(printf '%s' "$span" | tr '\001' '|')"; done ;;
    *) row readme "$cell" ;;
  esac
done
rtool=$(sed -n 's/.*ran on \([^,]*\), \([0-9-]*\).*/\1/p' "$r" | head -1)
rdate=$(sed -n 's/.*ran on [^,]*, \([0-9-]*\).*/\1/p' "$r" | head -1)
emit "{\"sheet\":\"$slug\",\"fact\":\"tool\",\"in\":\"readme\",\"version\":\"$rtool\",\"date\":\"$rdate\"}"

# ---- links, words, sources. Atomic facts: one line per link and per source, never pre-counted or de-duplicated.
promo=$(awk '/^## From the course/{s=1;next} /^## /{s=0} s' "$r")
printf '%s\n' "$promo" | { grep -o 'https://[^) ]*' || true; } | while IFS= read -r u; do
  camp=$(printf '%s' "$u" | sed -n 's/.*utm_campaign=\([A-Za-z0-9._-]*\).*/\1/p')
  emit "{\"sheet\":\"$slug\",\"fact\":\"promo_link\",\"campaign\":\"$camp\"}"
  case "$u" in *coursera.org/learn/*) emit "{\"sheet\":\"$slug\",\"fact\":\"course_link\",\"campaign\":\"$camp\"}" ;; esac
done
# banned words: everything except the Sources block, image alt text included
for w in free beginner; do
  if awk '/^## Sources/{s=1;next} /^## /{s=0} !s' "$r" | grep -qiw "$w"; then emit "{\"sheet\":\"$slug\",\"fact\":\"banned_word\",\"word\":\"$w\"}"; fi
done
for n in $(grep -o 'cite = [0-9]*' "$c" | sed 's/cite = //' | sort -un); do emit "{\"sheet\":\"$slug\",\"fact\":\"cite\",\"n\":$n}"; done
# sources: only the Sources block, up to the next heading
awk '/^## Sources/{s=1;next} /^## /{s=0} s' "$r" | { grep -o 'https://[^) ]*' || true; } | while IFS= read -r u; do emit "{\"sheet\":\"$slug\",\"fact\":\"source\"}"; done
