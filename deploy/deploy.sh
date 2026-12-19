#!/usr/bin/env bash
# Беш Ташта: деплой одной командой с вашего компьютера.
#
#   ./deploy/deploy.sh setup        первый раз: Docker и папки на чистом сервере
#   ./deploy/deploy.sh              всё целиком (= all)
#   ./deploy/deploy.sh admin        только админка        (site, web, functions, db, proxy, supabase)
#   ./deploy/deploy.sh secrets      залить supabase/functions/.env на сервер и перезапустить функции
#   ./deploy/deploy.sh status       состояние          (logs, info, backup, psql, owner …)
#   ./deploy/deploy.sh help         все команды
#
# Настройки — deploy/deploy.env (образец: deploy/deploy.env.example).
# Если SERVER пустой или задан LOCAL=1 — команды выполняются на этой машине
# (удобно, когда скрипт запущен прямо на сервере после git pull).
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CONF="$ROOT/deploy/deploy.env"
die() { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }
log() { printf '\033[1;36m==>\033[0m %s\n' "$*"; }

[ -f "$CONF" ] || die "Нет deploy/deploy.env. Создайте: cp deploy/deploy.env.example deploy/deploy.env"
# shellcheck disable=SC1090
. "$CONF"
REMOTE_DIR=${REMOTE_DIR:-/opt/besh-tashta}

cmd=${1:-all}; shift || true

# Версия кода, которая уезжает на сервер
revision() {
  local r
  r=$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo nogit)
  git -C "$ROOT" diff --quiet HEAD -- deploy admin website supabase 2>/dev/null || r="$r+изменения"
  echo "$r $(date '+%Y-%m-%d %H:%M')"
}

# ---------------------------------------------------- запуск на этой машине
if [ -z "${SERVER:-}" ] || [ "${LOCAL:-0}" = 1 ]; then
  [ "$cmd" != setup ] || exec bash "$ROOT/deploy/server.sh" setup "$REMOTE_DIR"
  [ "$cmd" != secrets ] || die "secrets нужен только для удалённого сервера: правьте $REMOTE_DIR/supabase/functions.env и запустите functions"
  revision > "$ROOT/REVISION"
  exec "$ROOT/deploy/server.sh" "$cmd" "$@"
fi

# ------------------------------------------------------- удалённый сервер
SSH_OPTS=(-p "${SSH_PORT:-22}" -o ServerAliveInterval=30 -o ConnectTimeout=15)
ssh_run() { # ssh_run <команда server.sh> [аргументы…]
  local q="" a
  for a in "$@"; do q+=" $(printf '%q' "$a")"; done
  local tty=(); [ -t 0 ] && [ -t 1 ] && tty=(-t)
  ssh "${SSH_OPTS[@]}" ${tty[@]+"${tty[@]}"} "$SERVER" "$REMOTE_DIR/app/deploy/server.sh$q"
}

sync_code() {
  log "Заливаю код на $SERVER:$REMOTE_DIR/app ($(revision))"
  revision > "$ROOT/REVISION"
  (cd "$ROOT" && rsync -az --delete -e "ssh ${SSH_OPTS[*]}" \
      --exclude node_modules --exclude dist --exclude .DS_Store --exclude '*.tsbuildinfo' \
      --exclude .env --exclude 'supabase/.temp' --exclude 'supabase/.branches' \
      REVISION deploy admin website supabase "$SERVER:$REMOTE_DIR/app/")
  rm -f "$ROOT/REVISION"
}

case "$cmd" in
  setup)
    log "Готовлю сервер $SERVER"
    ssh "${SSH_OPTS[@]}" "$SERVER" "bash -s -- setup $(printf '%q' "$REMOTE_DIR")" < "$ROOT/deploy/server.sh"
    ;;
  secrets)
    f="$ROOT/supabase/functions/.env"
    [ -f "$f" ] || die "Нет $f (образец: supabase/functions/.env.example)"
    sync_code
    log "Заливаю ключи функций → $REMOTE_DIR/supabase/functions.env"
    scp -q -P "${SSH_PORT:-22}" "$f" "$SERVER:$REMOTE_DIR/supabase/functions.env"
    ssh "${SSH_OPTS[@]}" "$SERVER" "chmod 600 $(printf '%q' "$REMOTE_DIR/supabase/functions.env")"
    ssh_run functions
    ;;
  apk)
    # Собрать APK под этот сервер и выложить: https://<SITE_DOMAIN>/download/besh-tashta.apk
    FLUTTER=${FLUTTER:-$(command -v flutter || echo "$HOME/flutter/bin/flutter")}
    [ -x "$FLUTTER" ] || die "Нет flutter (задайте FLUTTER=/путь/к/flutter)"
    anon=$(ssh "${SSH_OPTS[@]}" "$SERVER" "grep -m1 ^ANON_KEY= $(printf '%q' "$REMOTE_DIR/supabase/.env") | cut -d= -f2-")
    [ -n "$anon" ] || die "Не удалось прочитать ANON_KEY с сервера"
    [ -f "$ROOT/android/key.properties" ] || log "Нет android/key.properties — APK будет подписан отладочным ключом"
    log "Собираю APK под https://$API_DOMAIN"
    (cd "$ROOT" && "$FLUTTER" build apk --release \
        --dart-define=SUPABASE_URL="https://$API_DOMAIN" \
        --dart-define=SUPABASE_ANON_KEY="$anon" \
        --dart-define=ELQR_MOCK="${APK_ELQR_MOCK:-true}" "$@")
    ver=$(grep -m1 '^version:' "$ROOT/pubspec.yaml" | awk '{print $2}' | tr '+' '-')
    name="besh-tashta-$ver-$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || date +%s).apk"
    ssh "${SSH_OPTS[@]}" "$SERVER" "mkdir -p $(printf '%q' "$REMOTE_DIR/downloads")"
    scp -q -P "${SSH_PORT:-22}" "$ROOT/build/app/outputs/flutter-apk/app-release.apk" "$SERVER:$REMOTE_DIR/downloads/$name"
    ssh "${SSH_OPTS[@]}" "$SERVER" "cd $(printf '%q' "$REMOTE_DIR/downloads") && cp -f $name besh-tashta.apk && chmod 644 *.apk"
    log "Готово: https://${SITE_DOMAIN%%,*}/download/besh-tashta.apk  (эта версия: /download/$name)"
    ;;
  # Команды без заливки кода
  status|ps|logs|restart|backup|cron|owner|psql|info|keys|down|gateway|help|-h|--help)
    ssh_run "$cmd" "$@"
    ;;
  # Всё остальное: сначала свежий код, потом команда
  *)
    sync_code
    ssh_run "$cmd" "$@"
    ;;
esac
