#!/usr/bin/env bash
# judge.sh SHEET_DIR : read facts (scripts/facts.sh) and give one verdict per shape J1..J6.
# Interim judge. Same shapes the pv SHACL gate takes over; facts stay the interface.
set -eu
d="${1%/}"; here=$(cd "$(dirname "$0")" && pwd)
f=$(mktemp); trap 'rm -f "$f"' EXIT
bash "$here/facts.sh" "$d" > "$f"
fail=0
say() { printf '%s %s\n' "$1" "$2"; [ "$1" = FAIL ] && fail=1 || true; }
rows() { grep "\"fact\":\"row\",\"in\":\"$1\"" "$f" | sed 's/.*"code":"//' | sort -u; }
val() { grep "\"fact\":\"tool\",\"in\":\"$1\"" "$f" | sed -n "s/.*\"$2\":\"\([^\"]*\)\".*/\1/p" | head -1; }

# J1 contract rows == README rows, both ways
a=$(rows contract); b=$(rows readme)
if [ -n "$a" ] && [ "$a" = "$b" ]; then say PASS "J1 rows match ($(echo "$a" | wc -l | tr -d ' '))"
else say FAIL "J1 rows differ: $(diff <(echo "$a") <(echo "$b") | grep '^[<>]' | head -5 | tr '\n' ';')"; fi

# J2 tool version and date: README equals contract
cv=$(val contract version); rv=$(val readme version); cd_=$(val contract date); rd=$(val readme date)
if [ -n "$cv" ] && [ "$cv" = "$rv" ] && [ "$cd_" = "$rd" ]; then say PASS "J2 tool $cv on $cd_"
else say FAIL "J2 tool/date: contract '$cv $cd_' vs readme '$rv $rd'"; fi

# J3 one utm_campaign, equal to contract id with dots as dashes
id=$(val contract id | tr . -); n=$(grep -c '"fact":"campaign"' "$f")
if [ "$n" = 1 ] && grep -q "\"fact\":\"campaign\",\"value\":\"$id\"" "$f"; then say PASS "J3 campaign $id"
else say FAIL "J3 campaign: want exactly one '$id', found $n"; fi

# J4 exactly one course link
c=$(sed -n 's/.*"fact":"course_links","count":\([0-9]*\).*/\1/p' "$f")
[ "$c" = 1 ] && say PASS "J4 one course link" || say FAIL "J4 course links: $c"

# J5 no banned words
if grep -q '"fact":"banned_word"' "$f"; then say FAIL "J5 banned word: $(sed -n 's/.*"word":"\([^"]*\)".*/\1/p' "$f" | tr '\n' ' ')"; else say PASS "J5 no banned words"; fi

# J6 every cite number has a source URL
ns=$(sed -n 's/.*"fact":"source_urls","count":\([0-9]*\).*/\1/p' "$f"); mx=$(sed -n 's/.*"fact":"cite","n":\([0-9]*\).*/\1/p' "$f" | sort -n | tail -1)
if [ -n "$mx" ] && [ "${ns:-0}" -ge "$mx" ]; then say PASS "J6 cites 1..$mx, $ns sources"; else say FAIL "J6 cite $mx but $ns source URLs"; fi

[ "$fail" = 0 ] && echo "JUDGE: PASS $d" || { echo "JUDGE: FAIL $d"; exit 1; }
