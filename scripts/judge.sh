#!/usr/bin/env bash
# judge.sh SHEET_DIR : read facts (scripts/facts.sh) and give one verdict per shape J0..J6.
# Interim judge. Same shapes the pv SHACL gate takes over; facts stay the interface.
set -euo pipefail
d="${1%/}"; here=$(cd "$(dirname "$0")" && pwd)
f=$(mktemp); trap 'rm -f "$f"' EXIT
bash "$here/facts.sh" "$d" > "$f"
fail=0
say() { printf '%s %s\n' "$1" "$2"; [ "$1" = FAIL ] && fail=1 || true; }
rows() { { grep "\"fact\":\"row\",\"in\":\"$1\"" "$f" || true; } | sed 's/.*"code":"//' | sort; }
val() { { grep "\"fact\":\"tool\",\"in\":\"$1\"" "$f" || true; } | sed -n "s/.*\"$2\":\"\([^\"]*\)\".*/\1/p" | head -1; }

pv=$(val contract provenance)
case "$pv" in
  verified|catalogue-derived) say PASS "J0 provenance $pv" ;;
  readme-derived) say PASS "J0 provenance readme-derived"; echo "WARN contract derived from the README; commands not independently re-run (truth gate pending)" ;;
  *) say FAIL "J0 provenance '$pv' not one of verified, catalogue-derived, readme-derived" ;;
esac

# J1 contract rows == README rows, both ways, as multisets (a repeated row is a difference)
a=$(rows contract); b=$(rows readme)
if [ -n "$a" ] && [ "$a" = "$b" ]; then say PASS "J1 rows match ($(echo "$a" | wc -l | tr -d ' '))"
else say FAIL "J1 rows differ: $(diff <(echo "$a") <(echo "$b") | grep '^[<>]' | head -5 | tr '\n' ';')"; fi

# J2 tool version and date: README equals contract
cv=$(val contract version); rv=$(val readme version); cd_=$(val contract date); rd=$(val readme date)
if [ -n "$cv" ] && [ -n "$cd_" ] && [ "$cv" = "$rv" ] && [ "$cd_" = "$rd" ]; then say PASS "J2 tool $cv on $cd_"
else say FAIL "J2 tool/date: contract '$cv $cd_' vs readme '$rv $rd'"; fi

# J3 every link in "From the course" carries utm_campaign equal to the contract id (dots as dashes); at least one link
id=$(val contract id | tr . -)
np=$(grep -c '"fact":"promo_link"' "$f" || true); nok=$(grep -cF "\"fact\":\"promo_link\",\"campaign\":\"$id\"" "$f" || true)
if [ -n "$id" ] && [ "$np" -ge 1 ] && [ "$np" = "$nok" ]; then say PASS "J3 $np links, campaign $id"
else say FAIL "J3 campaign: want every one of $np promo links tagged '$id', $nok are"; fi

# J4 exactly one course link (counted per occurrence, not de-duplicated)
c=$(grep -c '"fact":"course_link"' "$f" || true)
[ "$c" = 1 ] && say PASS "J4 one course link" || say FAIL "J4 course links: $c"

# J5 no banned words
if grep -q '"fact":"banned_word"' "$f"; then say FAIL "J5 banned word: $(sed -n 's/.*"word":"\([^"]*\)".*/\1/p' "$f" | tr '\n' ' ')"; else say PASS "J5 no banned words"; fi

# J6 every cite number has a source URL
ns=$(grep -c '"fact":"source"' "$f" || true); mx=$(sed -n 's/.*"fact":"cite","n":\([0-9]*\).*/\1/p' "$f" | sort -n | tail -1)
if [ -n "$mx" ] && [ "${ns:-0}" -ge "$mx" ]; then say PASS "J6 cites 1..$mx, $ns sources"; else say FAIL "J6 cite $mx but $ns source URLs"; fi

[ "$fail" = 0 ] && echo "JUDGE: PASS $d" || { echo "JUDGE: FAIL $d"; exit 1; }
