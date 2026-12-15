#!/usr/bin/env bash
# Tests: scripts/dt-brief.rb — copia temporal, sin datos del operador.
set -uo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

mkdir -p "$T/scripts/lib" "$T/vitals/charter" "$T/vitals/ops"
cp "$SRC/scripts/dt-brief.rb" "$T/scripts/"
cp "$SRC/scripts/lib/dt_brief.rb" "$T/scripts/lib/"
cp "$SRC/vitals/charter/proyecto.md" "$T/vitals/charter/"

cd "$T"
export DT_ROOT="$T"
FAIL=0
b() { ruby scripts/dt-brief.rb "$@"; }

ok()   { if "$@" >/dev/null 2>&1; then echo "  OK   $DESC"; else echo "  FAIL $DESC"; FAIL=1; fi; }
nope() {
  "$@" >/dev/null 2>&1
  rc=$?
  if [ "$rc" -eq 1 ]; then echo "  OK   $DESC"; else echo "  FAIL $DESC (esperaba 1, salió $rc)"; FAIL=1; fi
}
eq() {
  local want="$1"; shift
  got=$("$@" 2>/dev/null | tr -d '\n')
  if [ "$got" = "$want" ]; then echo "  OK   $DESC"; else echo "  FAIL $DESC (esperaba '$want', salió '$got')"; FAIL=1; fi
}

echo "test-dt-brief (temp repo)"

DESC='sin uso en brief plantilla → missing-uso exit 0'
ok b missing-uso

DESC='set-uso app → escribe proyecto.md (no oficial)'
b set-uso app >/dev/null
eq app b uso

DESC='checkout oficial → set-uso vida va a proyecto.local.md'
touch vitals/ops/canonical-checkout.yaml
b set-uso vida >/dev/null
if [ -f vitals/charter/proyecto.local.md ] && ! grep -q 'uso: vida' vitals/charter/proyecto.md 2>/dev/null; then
  echo "  OK   brief local con vida, versionado sin sección nueva"
else
  echo "  FAIL brief local oficial"
  FAIL=1
fi

DESC='con uso definido → missing-uso exit 1'
nope b missing-uso

if [ "$FAIL" -eq 0 ]; then
  echo "test-dt-brief: todos OK"
else
  echo "test-dt-brief: falló"
  exit 1
fi