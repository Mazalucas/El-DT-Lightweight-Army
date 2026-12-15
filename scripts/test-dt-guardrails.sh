#!/usr/bin/env bash
# Tests: scripts/dt-guardrails.rb — copia temporal, no toca el repo.
set -uo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

mkdir -p "$T/scripts/lib" "$T/vitals/config" "$T/vitals/ops"
cp "$SRC/scripts/dt-guardrails.rb" "$T/scripts/"
cp "$SRC/scripts/lib/"*.rb "$T/scripts/lib/"
cp "$SRC/vitals/config/guardrails.yaml" "$T/vitals/config/"
cp "$SRC/vitals/config/canonical-publish.yaml" "$T/vitals/config/"
mkdir -p "$T/.cursor"
printf '%s\n' '{"hooks":{}}' > "$T/.cursor/hooks.json"

cd "$T"
git init -q
git config user.email "test@test.local"
git config user.name "Test"

export DT_ROOT="$T"
FAIL=0
g() { ruby scripts/dt-guardrails.rb "$@"; }
export -f g 2>/dev/null || true

ok()   { if "$@" >/dev/null 2>&1; then echo "  OK   $DESC"; else echo "  FAIL $DESC"; FAIL=1; fi; }
nope() {
  "$@" >/dev/null 2>&1
  rc=$?
  if [ "$rc" -eq 1 ]; then echo "  OK   $DESC"; else echo "  FAIL $DESC (esperaba 1, salió $rc)"; FAIL=1; fi
}
ask() {
  "$@" >/dev/null 2>&1
  rc=$?
  if [ "$rc" -eq 3 ]; then echo "  OK   $DESC"; else echo "  FAIL $DESC (esperaba 3, salió $rc)"; FAIL=1; fi
}

set_profile() {
  local val="$1"
  printf 'version: 1\nprofile: "%s"\n' "$val" > vitals/config/guardrails.yaml
}

on()  { set_profile "on"; }
off() { set_profile "off"; }

DESC="off: --no-verify permitido"; off
ok g hook shell --command "git commit --no-verify -m x"

DESC="off: cursor-shell allow"; off
ok bash -c 'printf %s "{\"command\":\"git commit --no-verify\"}" | DT_ROOT="'"$T"'" ruby scripts/dt-guardrails.rb hook cursor-shell | ruby -rjson -e "d=JSON.parse(STDIN.read); exit(d[\"permission\"]==\"allow\"?0:1)"'

on
DESC="on: --no-verify frena"; nope g hook shell --command "git commit --no-verify -m x"
DESC="on: commit -n frena"; nope g hook shell --command "git commit -n -m x"
DESC="on: commit -nm frena"; nope g hook shell --command "git commit -nm x"
DESC="on: commit -anm frena"; nope g hook shell --command "git commit -anm x"
DESC='on: mensaje con -n ok'; ok g hook shell --command 'git commit -m "fix -n flag"'
DESC='on: commit -m -n ok'; ok g hook shell --command 'git commit -m -n'
DESC="on: commit -am ok"; ok g hook shell --command "git commit -am x"
DESC="on: push -n ok"; ok g hook shell --command "git push -n"
DESC="on: HUSKY=0 frena"; nope g hook shell --command "HUSKY=0 git commit -m x"
DESC="on: env HUSKY=0 frena"; nope g hook shell --command "env HUSKY=0 git commit -m x"
DESC="on: core.hooksPath frena"; nope g hook shell --command "git -c core.hooksPath=/dev/null commit -m x"
DESC="on: cadena con --no-verify frena"; nope g hook shell --command "npm test && git commit --no-verify -m x"
DESC="on: && pegado frena"; nope g hook shell --command "npm test&&git commit -n -m x"
DESC="on: git -C commit -n frena"; nope g hook shell --command "git -C . commit -n -m x"
DESC="on: git -C commit ok"; ok g hook shell --command "git -C . commit -m x"
DESC="on: multilínea --no-verify frena"; nope g hook shell --command $'echo ok\ngit commit --no-verify -m x'
DESC="on: barra invertida frena"; nope g hook shell --command $'git commit \\\n --no-verify -m x'
DESC="on: core.hookspath minúsculas frena"; nope g hook shell --command "git -c core.hookspath=/dev/null commit -m x"
DESC="on: --no-verif frena"; nope g hook shell --command "git commit --no-verif -m x"
DESC="on: paréntesis frena"; nope g hook shell --command "(git commit -n -m x)"
DESC="on: if/then frena"; nope g hook shell --command "if true; then git commit -n -m x; fi"
DESC="on: llaves frena"; nope g hook shell --command "{ git commit -n -m x; }"
DESC="on: background & frena"; nope g hook shell --command "echo x & git commit -n -m x"
DESC="on: time frena"; nope g hook shell --command "time git commit -n -m x"
DESC="on: /usr/bin/git frena"; nope g hook shell --command "/usr/bin/git commit -n -m x"
DESC="on: sudo -u frena"; nope g hook shell --command "sudo -u x git commit -n -m x"
DESC="on: export HUSKY=0 frena"; nope g hook shell --command "export HUSKY=0; git commit -m x"
DESC="on: HUSKY=10 ok"; ok g hook shell --command "HUSKY=10 git commit -m x"
DESC="on: commit -tn ok"; ok g hook shell --command "git commit -tn plantilla"
DESC='on: mensaje HUSKY=0 ok'; ok g hook shell --command 'git commit -m "HUSKY=0 explicado"'
DESC="on: --fixup -n es el argumento"; ok g hook shell --command "git commit --fixup -n"
DESC="on: bang frena"; nope g hook shell --command "! git commit -n -m x"
DESC="on: exec frena"; nope g hook shell --command "exec git commit -n -m x"
DESC="on: nohup frena"; nope g hook shell --command "nohup git commit -n -m x"
DESC="on: xargs frena"; nope g hook shell --command "xargs git commit -n"
DESC="on: time -p frena"; nope g hook shell --command "time -p git commit -n -m x"
DESC="on: GIT_CONFIG hooksPath frena"; nope g hook shell --command "GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.hooksPath GIT_CONFIG_VALUE_0=/dev/null git commit -m x"
DESC="on: --no-verify con 2>&1 frena"; nope g hook shell --command "git commit -m x --no-verify 2>&1"
DESC="on: commit -m x 2>&1 ok"; ok g hook shell --command "git commit -m x 2>&1"
DESC="on: export HUSKY reapaga"; ok g hook shell --command "export HUSKY=0; export HUSKY=1; git commit -m x"
DESC='on: commit multilínea en comillas ok'; ok g hook shell --command $'git commit -m "titulo\n\ngit commit -n en cuerpo"'
DESC='on: grep DROP TABLE ok'; ok g hook shell --command 'grep -r "DROP TABLE" migrations/'

DESC="on: rm output ok"; ok g hook shell --command "rm -rf output/"
DESC="on: rm node_modules ok"; ok g hook shell --command "rm -rf packages/a/node_modules"
DESC="on: rm --force archivo ok"; ok g hook shell --command "rm --force archivo.txt"
DESC="on: rm ./output ok"; ok g hook shell --command "rm -rf ./output"
DESC="on: rm con 2>/dev/null ok"; ok g hook shell --command "rm -rf ./tmp/x 2>/dev/null"
DESC="on: rm src 2>&1 pregunta"; ask g hook shell --command "rm -rf src 2>&1"
DESC="on: rm flags al final pregunta"; ask g hook shell --command "rm src -rf"
DESC="on: rm -f archivo ok"; ok g hook shell --command "rm -f archivo.txt"
DESC="on: rm src pregunta"; ask g hook shell --command "rm -rf src"
DESC="on: rm --recursive --force src pregunta"; ask g hook shell --command "rm --recursive --force src"
DESC="on: rm -fR src pregunta"; ask g hook shell --command "rm -fR src"
DESC="on: rm mezcla pregunta"; ask g hook shell --command "rm -rf ~ output/"
DESC="on: rm parent pregunta"; ask g hook shell --command "rm -rf ../output"
DESC="on: rm / pregunta"; ask g hook shell --command "rm -rf /"

DESC="on: push --force pregunta"; ask g hook shell --command "git push --force"
DESC="on: git -C push --force pregunta"; ask g hook shell --command "git -C . push --force"
DESC="on: push --force-with-lease ok"; ok g hook shell --command "git push --force-with-lease"
DESC="on: push -fu pregunta"; ask g hook shell --command "git push -fu origin main"
DESC="on: push +refspec pregunta"; ask g hook shell --command "git push origin +main"
DESC="on: lease y force pregunta"; ask g hook shell --command "git push --force-with-lease --force"
DESC="on: branch --delete --force pregunta"; ask g hook shell --command "git branch --delete --force x"
DESC="on: clean -e -f pregunta"; ask g hook shell --command "git clean -e x -f"
DESC="on: git clean -nfd ok"; ok g hook shell --command "git clean -nfd"
DESC="on: git clean -fdx pregunta"; ask g hook shell --command "git clean -fdx"
DESC="on: npx firebase pregunta"; ask g hook shell --command "npx firebase deploy"
DESC="on: firebase --only= ok"; ok g hook shell --command "firebase deploy --only=hosting"
DESC='on: mensaje drop table ok'; ok g hook shell --command 'git commit -m "drop table users fix"'
DESC="on: echo firebase deploy ok"; ok g hook shell --command "echo firebase deploy"
DESC="on: reset --hard pregunta"; ask g hook shell --command "git reset --hard HEAD~1"
DESC="on: DROP TABLE pregunta"; ask g hook shell --command 'psql -c "DROP TABLE users"'
DESC='on: DROP TABLE pipe psql'; ask g hook shell --command 'echo "DROP TABLE users" | psql'
DESC='on: DROP TABLE heredoc psql'; ask g hook shell --command $'psql <<EOF\nDROP TABLE users;\nEOF'
DESC="on: firebase deploy pregunta"; ask g hook shell --command "firebase deploy"
DESC="on: firebase deploy --project pregunta"; ask g hook shell --command "firebase deploy --project prod"
DESC="on: firebase --only ok"; ok g hook shell --command "firebase deploy --only hosting"
DESC="on: push --delete pregunta"; ask g hook shell --command "git push --delete origin main"
DESC="on: push :rama pregunta"; ask g hook shell --command "git push origin :main"
DESC="on: push --mirror pregunta"; ask g hook shell --command "git push --mirror"
DESC="on: checkout -- . pregunta"; ask g hook shell --command "git checkout -- ."
DESC="on: checkout archivo ok"; ok g hook shell --command "git checkout -- archivo.ts"
DESC="on: restore . pregunta"; ask g hook shell --command "git restore ."
DESC="on: restore --staged . ok"; ok g hook shell --command "git restore --staged ."
DESC="on: stash clear pregunta"; ask g hook shell --command "git stash clear"
DESC="on: find -delete pregunta"; ask g hook shell --command "find . -name x -delete"
DESC="on: find sin delete ok"; ok g hook shell --command "find . -name x"
DESC="on: rm hook pre-commit frena"; nope g hook shell --command "rm .git/hooks/pre-commit"
DESC="on: chmod hook frena"; nope g hook shell --command "chmod -x .git/hooks/pre-commit"
DESC="on: redir hook frena"; nope g hook shell --command "echo x > .git/hooks/pre-commit"
DESC="on: git config alias frena"; nope g hook shell --command 'git config alias.c "commit --no-verify"'
DESC="on: ls hooks ok"; ok g hook shell --command "ls .git/hooks"
DESC="on: apply apagar pregunta"; ask g hook shell --command "ruby scripts/dt-guardrails.rb apply --phrase no"
DESC="on: bash -c no-verify frena"; nope g hook shell --command 'bash -c "git commit --no-verify -m x"'
DESC="on: eval commit -n frena"; nope g hook shell --command 'eval "git commit -n -m x"'
DESC="on: subshell commit -n frena"; nope g hook shell --command "echo \$(git commit -n -m x)"
DESC="on: bash -c rm pregunta"; ask g hook shell --command 'bash -c "rm -rf src"'
DESC="on: bash -c ls ok"; ok g hook shell --command 'bash -c "ls"'
DESC='on: commit con $(cat) ok'; ok g hook shell --command 'git commit -m "$(cat <<EOF
titulo

cuerpo
EOF
)"'

R="DT_ROOT=$T ruby scripts/dt-guardrails.rb"
DESC="cursor-shell deny JSON"; on
ok bash -c 'printf %s "{\"command\":\"git commit --no-verify\"}" | '"$R"' hook cursor-shell | ruby -rjson -e "d=JSON.parse(STDIN.read); exit(d[\"permission\"]==\"deny\" && d[\"user_message\"].to_s!='\'''\'' ?0:1)"'
DESC="cursor-shell ask JSON"; on
ok bash -c 'printf %s "{\"command\":\"rm -rf src\"}" | '"$R"' hook cursor-shell | ruby -rjson -e "d=JSON.parse(STDIN.read); exit(d[\"permission\"]==\"ask\"?0:1)"'
DESC="cursor-shell stdin vacío"; on
ok bash -c 'printf "" | '"$R"' hook cursor-shell | ruby -rjson -e "d=JSON.parse(STDIN.read); exit(d[\"permission\"]==\"allow\"?0:1)"'
DESC="cursor-shell JSON roto"; on
ok bash -c 'printf %s "{roto" | '"$R"' hook cursor-shell | ruby -rjson -e "d=JSON.parse(STDIN.read); exit(d[\"permission\"]==\"allow\"?0:1)"'

DESC="claude deny"; on
ok bash -c 'printf %s "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"git commit --no-verify\"}}" | '"$R"' hook claude | ruby -rjson -e "d=JSON.parse(STDIN.read); exit(d.dig(\"hookSpecificOutput\",\"permissionDecision\")==\"deny\"?0:1)"'
DESC="claude ask rm"; on
ok bash -c 'printf %s "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"rm -rf src\"}}" | '"$R"' hook claude | ruby -rjson -e "d=JSON.parse(STDIN.read); exit(d.dig(\"hookSpecificOutput\",\"permissionDecision\")==\"ask\"?0:1)"'
DESC="claude ls ok"; on
ok bash -c 'printf %s "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | '"$R"' hook claude >/dev/null'

off
bytes_before="$(wc -c < vitals/config/guardrails.yaml | tr -d ' ')"
DESC='apply "sin dudas no" no escribe'; ok g apply --phrase "sin dudas no"
test "$(wc -c < vitals/config/guardrails.yaml | tr -d ' ')" -eq "$bytes_before" || { echo "  FAIL apply mutó yaml"; FAIL=1; }

rm -f vitals/ops/guardrails.local.yaml vitals/ops/canonical-checkout.yaml
DESC='apply Sí en proyecto'; ok g apply --phrase "Sí"
DESC='proyecto on pre-commit instalado'; ok bash -c 'g status | grep -q "on (proyecto)" && g status | grep -q "pre-commit: instalado"'

rm -f vitals/ops/guardrails.local.yaml
on
printf 'version: 1\nactivated_at: "x"\n' > vitals/ops/canonical-checkout.yaml
bytes_before="$(wc -c < vitals/config/guardrails.yaml | tr -d ' ')"
DESC='apply sí checkout oficial → local'; ok g apply --phrase "sí"
test -f vitals/ops/guardrails.local.yaml || { echo "  FAIL falta local"; FAIL=1; }
test "$(wc -c < vitals/config/guardrails.yaml | tr -d ' ')" -eq "$bytes_before" || { echo "  FAIL mutó yaml versionado"; FAIL=1; }

off
rm -f vitals/ops/canonical-checkout.yaml
on
echo 'x=1' > .env
git add .env
DESC="pre-commit .env frena"; nope g git pre-commit
git reset HEAD -- .env >/dev/null 2>&1
echo 'x=1' > .env.example
git add .env.example
DESC="pre-commit .env.example ok"; ok g git pre-commit
git reset HEAD -- .env.example >/dev/null 2>&1

mkdir -p vitals/config
echo 'posture: team' > vitals/config/collaboration.yaml
git add vitals/config/collaboration.yaml
DESC="colab sin centinela ok"; ok g git pre-commit
git reset HEAD -- vitals/config/collaboration.yaml >/dev/null 2>&1
printf 'version: 1\nactivated_at: "x"\n' > vitals/ops/canonical-checkout.yaml
git add vitals/config/collaboration.yaml
DESC="colab con centinela frena"; nope g git pre-commit
git reset HEAD -- vitals/config/collaboration.yaml >/dev/null 2>&1
rm -f vitals/ops/canonical-checkout.yaml

on
printf 'key=sk-%s\n' "$(ruby -e 'print "a"*24')" > secret.txt
git add secret.txt
DESC="pre-commit secreto sk frena"; nope g git pre-commit
git reset HEAD -- secret.txt >/dev/null 2>&1
rm -f secret.txt

printf 'AWS_ACCESS_KEY_ID=AKIA%s\n' "$(ruby -e 'print "A"*16')" > secret.txt
git add secret.txt
DESC="pre-commit AKIA frena"; nope g git pre-commit
git reset HEAD -- secret.txt >/dev/null 2>&1
rm -f secret.txt

printf 'token=ghp_%s\n' "$(ruby -e 'print "a"*36')" > secret.txt
git add secret.txt
DESC="pre-commit ghp frena"; nope g git pre-commit
git reset HEAD -- secret.txt >/dev/null 2>&1
rm -f secret.txt

printf 'NEXT_PUBLIC_X=AIza%s\n' "$(ruby -e 'print "b"*35')" > secret.txt
git add secret.txt
DESC="pre-commit AIza ok"; ok g git pre-commit
git reset HEAD -- secret.txt >/dev/null 2>&1
rm -f secret.txt

rm -f .env a.txt
echo 'x=1' > a.txt
git add a.txt
git commit -q -m "base rename"
git mv -f a.txt .env
DESC="pre-commit rename a .env frena"; nope g git pre-commit
git reset HEAD -- .env >/dev/null 2>&1
rm -f .env
git reset --hard HEAD~1 >/dev/null 2>&1
rm -f a.txt

echo '{}' > tsconfig.build.json
git add tsconfig.build.json
DESC="pre-commit tsconfig avisa"; ok bash -c 'g git pre-commit 2>&1 | grep -q G3'
git reset HEAD -- tsconfig.build.json >/dev/null 2>&1
rm -f tsconfig.build.json

on
DESC='apply no apaga'; ok g apply --phrase "no"
DESC='status off'; ok bash -c 'g status | grep -q "off"'

DESC="doctor hygiene hooks /Users"
printf '{"x":"/Users/foo/bar"}' > .cursor/hooks.json
ok ruby -I"$T/scripts/lib" -e '
  require "dt_hygiene"
  errors = []
  err = ->(c, d) { errors << [c, d] }
  DtHygiene.check_hooks_paths(err)
  exit(errors.size == 1 && errors[0][0] == "guardrails-hooks" ? 0 : 1)
'
printf '%s\n' '{"hooks":{}}' > .cursor/hooks.json

DESC="doctor hygiene tracked .env"
echo 'leak=1' > .env
git add -f .env
ok ruby -I"$T/scripts/lib" -e '
  require "dt_hygiene"
  errors = []
  err = ->(c, d) { errors << [c, d] }
  DtHygiene.check_tracked_local(err)
  exit(errors.size == 1 && errors[0][0] == "tracked-local" ? 0 : 1)
'
git reset HEAD -- .env >/dev/null 2>&1
rm -f .env

if [ "$FAIL" -eq 0 ]; then
  echo "test-dt-guardrails: OK"
  exit 0
fi
echo "test-dt-guardrails: FAIL"
exit 1