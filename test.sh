#!/usr/bin/env bash
# Prueba dc con un 'docker' falso: no levanta nada.
set -euo pipefail
dc="$(cd "$(dirname "$0")" && pwd)/dc"
t="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$t"' EXIT
r="$t/www"
mkdir -p "$t/bin" "$r/shop/docker" "$r/My.App"
printf '#!/bin/sh\ncase "$*" in *"config --services") echo web; exit ;; esac\necho "$PWD|${APP_TYPE:-}|${DB_PORT:-}|$*"\n' > "$t/bin/docker"
chmod +x "$t/bin/docker"
export PATH="$t/bin:$PATH" DC_ROOT="$r"
unset APP_TYPE DB_PORT

s="$r/shop" a="$r/My.App"
echo 'services:' > "$s/docker/docker-compose.yml"
echo 'services:' > "$a/compose.yaml"
touch "$s/.env"
printf '# perfiles\nshop,tienda DB_PORT=5432 APP_TYPE=shop\ntools DB_PORT=5433 APP_TYPE=tools' > "$s/.dc"
git init -q "$s"
git -C "$s" add docker
git -C "$s" -c user.name=t -c user.email=t@t commit -qm x
git -C "$s" worktree add -q "$t/wt"   # worktree sin .dc ni .env
w="$t/wt"

check() { # <carpeta> <esperado> [args de dc...]
  local from="$1" want="$2" got; shift 2
  got="$(cd "$from" && "$dc" "$@" 2>&1)" || true
  [[ "$got" == "$want" ]] || { echo "FALLA dc $*: $got (esperado: $want)"; exit 1; }
}
env="--env-file $s/.env"
check "$s" "$s/docker|shop|5432|compose -p shop $env up -d"
check "$t" "$s/docker|shop|5432|compose -p shop $env up -d" up tienda
check "$a" "$s/docker|tools|5433|compose -p tools $env logs -f web" logs tools -f web
check "$s" "$s/docker|shop|5432|compose -p shop $env logs web" logs web
check "$w" "$w/docker|shop|5432|compose -p shop $env up -d"
check "$w" "$w/docker|tools|5433|compose -p tools $env ps" ps tools
check "$a" "$a|||compose -p my_app down" down
check "$t" "dc: no estas en un proyecto; usa: dc ps <proyecto> (ver dc --help)" ps
mkdir -p "$r/other/docker" "$a/src"
echo 'web DB_PORT=1' > "$r/other/.dc"
check "$s" "$s/docker|shop|5432|compose -p shop $env down web" down web
check "$a/src" "$a|||compose -p my_app ps" ps
check "$a/src" "$a/src|||compose ls" ls
mkdir -p "$s/api/docker"
echo 'services:' > "$s/api/docker/docker-compose.yml"
check "$s/api" "$s/api/docker|||compose -p api ps" ps
check "$t" "dc: no hay ningun perfil 'nada' en $r/*/.dc" up nada
echo 'x HOME=.' > "$a/.dc"
check "$a" "dc: .dc no puede definir HOME" ps
echo 'x PATH=.' > "$a/.dc"
check "$a" "dc: .dc no puede definir PATH" ps
echo 'x rm' > "$a/.dc"
check "$a" "dc: en .dc se esperaba VARIABLE=valor y hay: rm" ps
echo OK
