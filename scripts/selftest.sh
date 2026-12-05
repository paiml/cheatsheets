#!/usr/bin/env bash
# selftest.sh : the gate must pass a good sheet and refuse an empty one and a half-made one.
set -u
here=$(cd "$(dirname "$0")" && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mk_good() { # dir slug
  mkdir -p "$1/$2"
  printf 'x' > "$1/$2/$2-cheat-sheet.png"; printf 'x' > "$1/$2/$2-cheat-sheet.pdf"
  cat > "$1/$2/README.md" <<R
# Example cheat sheet
![Example cheat sheet listing seven commands in order](example-cheat-sheet.png)
[Course](https://www.coursera.org/learn/example?utm_source=sheet-page)
Sources: ran on tool 1.2.3, 2026-12-04.
R
  printf '[contract]\nid = "x"\n[[tool]]\nname = "t"\n' > "$1/$2/sheet.contract.toml"
  printf '[example](%s/)\n' "$2" > "$1/README.md"
}
rc=0
# 1. good sheet passes
mk_good "$t/good" example
bash "$here/gate.sh" "$t/good" >/dev/null || { echo "SELFTEST FAIL: good sheet refused"; rc=1; }
# 2. empty sheet directory is refused (floor)
mkdir -p "$t/empty/example"; : > "$t/empty/README.md"
bash "$here/gate.sh" "$t/empty" >/dev/null && { echo "SELFTEST FAIL: empty sheet accepted"; rc=1; }
# 3. sheet without the UTM link is refused
mk_good "$t/noutm" example; sed -i 's/?utm_source=sheet-page//' "$t/noutm/example/README.md"
bash "$here/gate.sh" "$t/noutm" >/dev/null && { echo "SELFTEST FAIL: missing UTM accepted"; rc=1; }
# 4. sheet with a script tag is refused
mk_good "$t/js" example; echo '<script>x</script>' >> "$t/js/example/README.md"
bash "$here/gate.sh" "$t/js" >/dev/null && { echo "SELFTEST FAIL: script tag accepted"; rc=1; }
# 5. no contract, empty contract, directory as contract, junk contract: each refused by R8 with a non-zero exit
r8() { # name mutation-command
  mk_good "$t/$1" example; ( cd "$t/$1/example" && eval "$2" )
  out=$(bash "$here/gate.sh" "$t/$1" 2>&1); code=$?
  [ "$code" -ne 0 ] && echo "$out" | grep -q '^FAIL R8' || { echo "SELFTEST FAIL: $1 not refused by R8 (exit $code)"; rc=1; }
}
r8 nocontract 'rm sheet.contract.toml'
r8 emptycontract ': > sheet.contract.toml'
r8 dircontract 'rm sheet.contract.toml; mkdir sheet.contract.toml; : > sheet.contract.toml/x'
r8 junkcontract "printf 'x' > sheet.contract.toml"
r8 contractonly "printf '[contract]\nid=x\n' > sheet.contract.toml"
r8 toolonly "printf '[[tool]]\nname=t\n' > sheet.contract.toml"
r8 legacytool "printf '[contract]\n[tool]\nname=t\n' > sheet.contract.toml"
r8 trailingjunk "printf '[contractfoo]\n[[toolfoo]]\n' > sheet.contract.toml"
[ "$rc" -eq 0 ] && echo "selftest OK (1 good accepted, 11 bad refused)"
exit "$rc"
