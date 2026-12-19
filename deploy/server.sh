#!/usr/bin/env bash
# Беш Ташта: деплой на сервере. Обычно его вызывает deploy/deploy.sh по SSH,
# но можно запускать и прямо на сервере: <REMOTE_DIR>/app/deploy/server.sh <команда>
#
# Раскладка на сервере:
#   <REMOTE_DIR>/app/        код из репозитория (deploy, admin, website, supabase)
#   <REMOTE_DIR>/supabase/   официальный self-hosted Supabase + .env с секретами + данные
#   <REMOTE_DIR>/backups/    бэкапы базы и файлов
set -euo pipefail

log()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

SUDO=""; [ "$(id -u)" -eq 0 ] || SUDO="sudo"

# --------------------------------------------------------------------------
# setup: подготовка чистого сервера. Запускается до того, как код залит
# (deploy.sh передаёт этот файл через stdin), поэтому идёт первым.
# --------------------------------------------------------------------------
if [ "${1:-}" = "setup" ]; then
  DIR=${2:?нужна папка}
  log "Пакеты: rsync, git, openssl, curl, jq"
  if command -v apt-get >/dev/null; then
    $SUDO apt-get update -qq
    DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -qq -y rsync git openssl curl jq ca-certificates cron >/dev/null
  elif command -v dnf >/dev/null; then
    $SUDO dnf install -q -y rsync git openssl curl jq ca-certificates cronie
  else
    die "Поддерживаются Debian/Ubuntu и RHEL/Fedora"
  fi
  if command -v docker >/dev/null && docker compose version >/dev/null 2>&1; then
    log "Docker уже есть: $(docker --version)"
  else
    log "Ставлю Docker Engine + Compose"
    curl -fsSL https://get.docker.com | $SUDO sh
    $SUDO systemctl enable --now docker
  fi
  if [ -n "$SUDO" ]; then
    $SUDO usermod -aG docker "$(id -un)"
    warn "Пользователь $(id -un) добавлен в группу docker: переподключитесь по SSH, если docker без sudo не работает."
  fi
  $SUDO mkdir -p "$DIR/app" "$DIR/backups"
  $SUDO chown -R "$(id -un):$(id -gn)" "$DIR"
  ver=$(docker compose version --short 2>/dev/null || $SUDO docker compose version --short)
  log "Готово. Docker Compose $ver (нужен 2.24.4+). Дальше: ./deploy/deploy.sh"
  exit 0
fi

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP=$(dirname "$HERE")
ROOT=$(dirname "$APP")
SB="$ROOT/supabase"
BK="$ROOT/backups"

[ -f "$HERE/deploy.env" ] || die "Нет $HERE/deploy.env (создайте из deploy.env.example)"
# shellcheck disable=SC1091
. "$HERE/deploy.env"
SUPABASE_REF=${SUPABASE_REF:-self-hosted/v0.8.6}
BACKUP_KEEP=${BACKUP_KEEP:-14}
PROXY_MODE=${PROXY_MODE:-caddy}
GATEWAY_DIR=${GATEWAY_DIR:-$ROOT/gateway}

case "${1:-}" in help|-h|--help) ;; *)
  command -v docker >/dev/null || die "Нет Docker. Сначала: ./deploy/deploy.sh setup" ;;
esac

COMPOSE_FILES="docker-compose.yml:docker-compose.override.yml"
[ "$PROXY_MODE" != gateway ] || COMPOSE_FILES="$COMPOSE_FILES:docker-compose.gateway.yml"
dc() {
  local args=() f files
  IFS=: read -r -a files <<<"$COMPOSE_FILES"
  for f in "${files[@]}"; do args+=(-f "$SB/$f"); done
  docker compose --project-directory "$SB" "${args[@]}" "$@"
}

# ---------------------------------------------------------------- .env
env_get() { grep -m1 "^$1=" "$SB/.env" 2>/dev/null | cut -d= -f2- || true; }
env_set() {
  if grep -q "^$1=" "$SB/.env"; then
    K="$1" V="$2" awk 'index($0, ENVIRON["K"] "=") == 1 { print ENVIRON["K"] "=" ENVIRON["V"]; next } { print }' \
      "$SB/.env" > "$SB/.env.tmp"
    cat "$SB/.env.tmp" > "$SB/.env" && rm -f "$SB/.env.tmp"
  else
    printf '%s=%s\n' "$1" "$2" >> "$SB/.env"
  fi
}

# ------------------------------------------------------------- база
psql_db() {
  dc exec -T -e PGPASSWORD="$(env_get POSTGRES_PASSWORD)" db \
    psql -h 127.0.0.1 -U "${PSQL_USER:-postgres}" -d postgres -v ON_ERROR_STOP=1 -X -q "$@"
}

# ==========================================================================
# init: один раз — скачать Supabase нужной версии и создать секреты
# ==========================================================================
cmd_init() {
  if [ ! -f "$SB/docker-compose.yml" ]; then
    log "Скачиваю self-hosted Supabase ($SUPABASE_REF)"
    tmp=$(mktemp -d)
    git clone -q --filter=blob:none --no-checkout --depth=1 --branch "$SUPABASE_REF" \
      https://github.com/supabase/supabase "$tmp/s"
    (cd "$tmp/s" && git sparse-checkout set docker && git checkout -q)
    mkdir -p "$SB"
    cp -a "$tmp/s/docker/." "$SB/"
    rm -rf "$tmp" "$SB/volumes/functions/hello"
    printf '# Supabase self-hosted version stamp. Managed by setup.sh / update.sh.\nref=%s\n' \
      "$SUPABASE_REF" > "$SB/.supabase-version"
  fi

  if [ ! -f "$SB/.env" ]; then
    log "Создаю секреты (пароль базы, JWT, ключи API)"
    cp "$SB/.env.example" "$SB/.env"
    chmod 600 "$SB/.env"
    (cd "$SB" && sh utils/generate-keys.sh --update-env >/dev/null)
    rm -f "$SB/.env.old"
    env_set DASHBOARD_USERNAME "besh"
    env_set SEND_SMS_HOOK_SECRET "v1,whsec_$(openssl rand -base64 32)"
    env_set PUSH_DISPATCH_SECRET "$(openssl rand -hex 32)"
  fi

  if [ ! -f "$SB/functions.env" ]; then
    log "Создаю functions.env (ключи ELQR, SMS, FCM, Claude) из образца"
    grep -Ev '^(PUSH_DISPATCH_SECRET|SEND_SMS_HOOK_SECRET|ELQR_CALLBACK_URL)=' \
      "$APP/supabase/functions/.env.example" > "$SB/functions.env"
    chmod 600 "$SB/functions.env"
  fi
}

# Настройки из deploy.env → .env Supabase. Выполняется при каждом деплое.
configure() {
  [ -f "$SB/.env" ] || cmd_init
  for v in SITE_DOMAIN ADMIN_DOMAIN API_DOMAIN; do
    [ -n "${!v:-}" ] || die "В deploy.env не задан $v"
  done
  local site_first=${SITE_DOMAIN%%,*}
  env_set COMPOSE_FILE "$COMPOSE_FILES"
  env_set EDGE_NETWORK "${EDGE_NETWORK:-edge}"
  env_set SITE_DOMAIN "$SITE_DOMAIN"
  env_set ADMIN_DOMAIN "$ADMIN_DOMAIN"
  env_set API_DOMAIN "$API_DOMAIN"
  env_set SUPABASE_PUBLIC_URL "https://$API_DOMAIN"
  env_set API_EXTERNAL_URL "https://$API_DOMAIN/auth/v1"
  env_set SITE_URL "https://$ADMIN_DOMAIN"
  env_set ADDITIONAL_REDIRECT_URLS "https://$ADMIN_DOMAIN/**,https://$site_first/**"
  env_set SEND_SMS_HOOK_URI "https://$API_DOMAIN/functions/v1/send-sms"
  env_set SMS_TEST_OTP "${SMS_TEST_OTP:-}"
  # Вход только по телефону
  env_set ENABLE_PHONE_SIGNUP true
  env_set ENABLE_PHONE_AUTOCONFIRM true
  env_set ENABLE_EMAIL_SIGNUP false
  env_set ENABLE_ANONYMOUS_USERS false
  env_set DISABLE_SIGNUP false
  env_set JWT_EXPIRY 3600
  env_set POOLER_TENANT_ID besh-tashta
  env_set STUDIO_DEFAULT_ORGANIZATION "Беш Ташта"
  env_set STUDIO_DEFAULT_PROJECT "Беш Ташта"
  cp "$HERE/docker-compose.override.yml" "$HERE/docker-compose.gateway.yml" "$SB/"
  printf '%s\n' "$(cat "$APP/REVISION" 2>/dev/null || echo unknown)" > "$SB/.besh-revision"
}

# ==========================================================================
# Части деплоя
# ==========================================================================
cmd_supabase() {
  configure
  sync_functions
  log "Скачиваю образы Supabase"
  dc pull --quiet --ignore-buildable
  log "Запускаю Supabase (ждём, пока все сервисы станут healthy)"
  dc up -d --remove-orphans --wait --wait-timeout 600 \
    db supavisor auth rest realtime storage imgproxy meta functions api-gw studio
}

sync_functions() {
  rsync -a --delete \
    --exclude main --exclude deno.jsonc --exclude '.env*' --exclude .gitignore \
    "$APP/supabase/functions/" "$SB/volumes/functions/"
}

cmd_functions() {
  configure
  log "Edge Functions: $(cd "$APP/supabase/functions" && ls -d */ | grep -v '^_' | tr -d / | tr '\n' ' ')"
  sync_functions
  # Пересоздаём (а не restart), чтобы подхватились и код, и functions.env.
  dc up -d --force-recreate --no-deps --wait functions
}

cmd_migrate() {
  configure
  dc up -d --wait db storage >/dev/null
  psql_db -c "create schema if not exists supabase_migrations;
              create table if not exists supabase_migrations.schema_migrations
                (version text primary key, statements text[], name text);"
  local applied pending=() f base
  applied=$(psql_db -At -c "select version from supabase_migrations.schema_migrations")
  for f in "$APP"/supabase/migrations/*.sql; do
    base=$(basename "$f" .sql)
    grep -qx "${base%%_*}" <<<"$applied" || pending+=("$f")
  done
  if [ ${#pending[@]} -eq 0 ]; then
    log "База: новых миграций нет"
  else
    [ -z "$applied" ] || backup_db "before-migrate"
    for f in "${pending[@]}"; do
      base=$(basename "$f" .sql)
      log "Миграция $base"
      { cat "$f"
        printf "\ninsert into supabase_migrations.schema_migrations (version, name) values ('%s', '%s');\n" \
          "${base%%_*}" "${base#*_}"
      } | psql_db --single-transaction -f - \
        || die "Миграция $base не применилась (изменения этой миграции откатаны)"
    done
  fi
  push_secrets
}

# Адрес и секрет push-dispatch в Vault: по ним база отправляет push.
push_secrets() {
  psql_db -v url="http://functions:9000/push-dispatch" -v secret="$(env_get PUSH_DISPATCH_SECRET)" >/dev/null <<'SQL'
select vault.update_secret(id, :'url') from vault.secrets where name = 'push_dispatch_url';
select vault.create_secret(:'url', 'push_dispatch_url')
 where not exists (select 1 from vault.secrets where name = 'push_dispatch_url');
select vault.update_secret(id, :'secret') from vault.secrets where name = 'push_dispatch_secret';
select vault.create_secret(:'secret', 'push_dispatch_secret')
 where not exists (select 1 from vault.secrets where name = 'push_dispatch_secret');
SQL
}

cmd_web() {   # cmd_web [site] [admin]
  configure
  local svcs=("$@"); [ ${#svcs[@]} -gt 0 ] || svcs=(site admin)
  log "Собираю и выкатываю: ${svcs[*]}"
  dc build --pull "${svcs[@]}"
  dc up -d --no-deps --wait "${svcs[@]}"
}

cmd_proxy() {
  configure
  log "Caddy (HTTPS): запуск / перечитать Caddyfile"
  dc up -d --no-deps caddy
  # Сразу после старта Caddy ещё пишет /config/dashboard-auth — несколько попыток.
  local i
  for i in 1 2 3 4 5 6; do
    if dc exec -T caddy caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile 2>/dev/null; then
      return 0
    fi
    sleep 3
  done
  dc logs --tail=30 caddy
  die "Caddy не принял Caddyfile"
}

cmd_all() {
  cmd_supabase
  cmd_migrate
  cmd_web site admin
  cmd_proxy
  if [ "$PROXY_MODE" = gateway ]; then
    cmd_gateway
    if wait_certs; then cmd_gateway; fi
  fi
  cmd_info
  log "Готово ($(cat "$SB/.besh-revision"))"
}

# --------------------------------------------------------------------------
# gateway: конфиг для чужого шлюза nginx (PROXY_MODE=gateway).
# Порт 80 наших доменов → besh-caddy:80 (там же проверка Let's Encrypt).
# Порт 443 — с сертификатом, который получил Caddy; блок появляется, когда
# сертификат готов. Конфиг проверяется nginx -t; при ошибке — откат.
# Один раз в шлюз монтируются (см. README):
#   $GATEWAY_DIR/besh.conf  → /etc/nginx/conf.d/besh.conf
#   $GATEWAY_DIR/sites      → /etc/nginx/besh
#   том besh_caddy_data      → /etc/besh-certs
# --------------------------------------------------------------------------
CERTS=caddy/certificates/acme-v02.api.letsencrypt.org-directory

all_domains() { echo ${SITE_DOMAIN//,/ } "$ADMIN_DOMAIN" "$API_DOMAIN"; }
has_cert() { dc exec -T caddy test -s "/data/$CERTS/$1/$1.crt" 2>/dev/null; }

gateway_conf() {
  local d
  echo "# Создано server.sh gateway — не править руками."
  for d in $(all_domains); do
    cat <<CONF

server {
  listen 80;
  server_name $d;
  location / {
    set \$besh http://besh-caddy:80;
    proxy_pass \$besh;
    proxy_set_header Host \$host;
    proxy_set_header X-Forwarded-For \$remote_addr;
  }
}
CONF
    if has_cert "$d"; then
      cat <<CONF

server {
  listen 443 ssl;
  http2 on;
  server_name $d;
  ssl_certificate     /etc/besh-certs/$CERTS/$d/$d.crt;
  ssl_certificate_key /etc/besh-certs/$CERTS/$d/$d.key;
  ssl_protocols TLSv1.2 TLSv1.3;
  client_max_body_size 210m;
  location / {
    set \$besh https://besh-caddy:443;
    proxy_pass \$besh;
    proxy_ssl_server_name on;
    proxy_ssl_name \$host;
    proxy_http_version 1.1;
    proxy_set_header Host \$host;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection \$connection_upgrade;
    proxy_set_header X-Forwarded-For \$remote_addr;
    proxy_set_header X-Forwarded-Proto https;
    proxy_request_buffering off;
    proxy_buffering off;
    proxy_read_timeout 420s;
    proxy_send_timeout 420s;
  }
}
CONF
    else
      warn "Сертификата для $d пока нет: только HTTP (Caddy получает его через шлюз)"
    fi
  done
}

cmd_gateway() {
  [ "$PROXY_MODE" = gateway ] || { log "PROXY_MODE=$PROXY_MODE: шлюз не используется"; return 0; }
  [ -n "${GATEWAY_CONTAINER:-}" ] || die "В deploy.env не задан GATEWAY_CONTAINER"
  mkdir -p "$GATEWAY_DIR/sites"
  [ -f "$GATEWAY_DIR/besh.conf" ] || printf '# Беш Ташта: %s\ninclude /etc/nginx/besh/*.conf;\n' "$GATEWAY_DIR" > "$GATEWAY_DIR/besh.conf"
  if ! docker exec "$GATEWAY_CONTAINER" test -f /etc/nginx/conf.d/besh.conf 2>/dev/null; then
    warn "Шлюз $GATEWAY_CONTAINER ещё не подключён: смонтируйте $GATEWAY_DIR/besh.conf, $GATEWAY_DIR/sites и том besh_caddy_data (deploy/README.md)"
    return 0
  fi
  local conf="$GATEWAY_DIR/sites/besh-tashta.conf" new
  new=$(gateway_conf)
  if [ -f "$conf" ] && [ "$new" = "$(cat "$conf")" ]; then
    docker exec "$GATEWAY_CONTAINER" nginx -s reload 2>/dev/null   # продлённые сертификаты
    log "Шлюз: конфиг без изменений, nginx перечитан"
    return 0
  fi
  [ ! -f "$conf" ] || cp "$conf" "$conf.prev"
  printf '%s\n' "$new" > "$conf"
  if docker exec "$GATEWAY_CONTAINER" nginx -t -q; then
    docker exec "$GATEWAY_CONTAINER" nginx -s reload
    log "Шлюз $GATEWAY_CONTAINER: конфиг обновлён"
  else
    if [ -f "$conf.prev" ]; then mv "$conf.prev" "$conf"; else rm -f "$conf"; fi
    die "nginx -t не прошёл — конфиг шлюза возвращён как был"
  fi
}

# Ждать сертификаты Caddy (до 3 минут)
wait_certs() {
  local d i
  for i in $(seq 36); do
    for d in $(all_domains); do
      has_cert "$d" || { sleep 5; continue 2; }
    done
    return 0
  done
  warn "Не все сертификаты готовы: проверьте DNS и ./deploy/deploy.sh logs caddy, затем ./deploy/deploy.sh gateway"
  return 1
}

# ==========================================================================
# Обслуживание
# ==========================================================================
backup_db() {
  mkdir -p "$BK"
  local f="$BK/db-$(date +%Y%m%d-%H%M%S)${1:+-$1}.dump"
  log "Бэкап базы → $f"
  dc exec -T -e PGPASSWORD="$(env_get POSTGRES_PASSWORD)" db \
    pg_dump -h 127.0.0.1 -U supabase_admin -d postgres -Fc > "$f.part"
  mv "$f.part" "$f"
}

cmd_backup() {
  backup_db ""
  local f="$BK/storage-$(date +%Y%m%d-%H%M%S).tgz"
  log "Бэкап файлов (Storage) → $f"
  docker run --rm -v "$SB/volumes/storage:/s:ro" alpine tar czf - -C /s . > "$f.part"
  mv "$f.part" "$f"
  # Оставить последние BACKUP_KEEP каждого вида
  for kind in db storage; do
    ls -1t "$BK"/$kind-* 2>/dev/null | tail -n +$((BACKUP_KEEP + 1)) | xargs -r rm -f || true
  done
  du -sh "$BK" | awk '{print "Всего бэкапов: " $1}'
}

cmd_cron() {
  local line="30 21 * * * $HERE/server.sh backup >> $BK/backup.log 2>&1 # besh-tashta"
  local gw="15 4 * * * $HERE/server.sh gateway >> $BK/gateway.log 2>&1 # besh-tashta"
  [ "$PROXY_MODE" = gateway ] || gw=""
  ( crontab -l 2>/dev/null | grep -v '# besh-tashta' || true; echo "$line"; [ -z "$gw" ] || echo "$gw" ) | crontab -
  [ -z "$gw" ] || log "Ежедневно шлюз перечитывает продлённые сертификаты"
  log "Ежедневный бэкап в 03:30 по Бишкеку (21:30 UTC) включён: crontab -l"
}

cmd_seed() {
  warn "Демо-данные (supabase/seed.sql) — только для тестового сервера, НЕ для боевого."
  read -r -p "Введите seed, чтобы продолжить: " ans
  [ "$ans" = "seed" ] || die "Отменено"
  psql_db -f - < "$APP/supabase/seed.sql" >/dev/null
  log "Демо-данные загружены. Для входа по демо-номерам задайте SMS_TEST_OTP в deploy.env."
}

cmd_owner() {
  local phone=${1:?укажите номер: owner 996700000001}
  phone=$(tr -cd '0-9' <<<"$phone")
  local n
  n=$(psql_db -At -v phone="$phone" <<'SQL'
with p as (select id from public.profiles where phone = :'phone')
insert into public.staff (user_id, role) select id, 'owner' from p
on conflict do nothing returning user_id;
SQL
)
  if [ -n "$n" ]; then log "$phone теперь владелец (owner)"
  else warn "Не назначено: номер $phone должен сначала один раз войти в приложение или админку (или уже сотрудник)"; fi
}

# --------------------------------------------------------------------------
# dev-otp: один код входа для всех номеров (пока нет SMS-шлюза).
# GoTrue хранит не код, а sha224(телефон || код) в auth.users.confirmation_token
# и auth.one_time_tokens.token_hash; триггеры подменяют хэш на хэш постоянного
# кода. Клиентов это не касается. ТОЛЬКО на время тестов: войти можно в любой
# аккаунт, включая владельца. Не миграция — в боевую схему не попадает.
# --------------------------------------------------------------------------
cmd_dev_otp() {
  local code=${2:-${DEV_OTP_CODE:-123456}}
  case "${1:-status}" in
    on)
      [[ "$code" =~ ^[0-9]{6}$ ]] || die "Код — 6 цифр"
      PSQL_USER=supabase_admin psql_db -v code="$code" <<'SQL'
create schema if not exists besh_dev;
revoke all on schema besh_dev from public;
select format($f$create or replace function besh_dev.code() returns text language sql immutable as $b$ select %L::text $b$$f$, :'code') \gexec

create or replace function besh_dev.fix_user_otp() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if coalesce(new.phone, '') <> '' and coalesce(new.confirmation_token, '') <> '' then
    new.confirmation_token := encode(sha224(convert_to(new.phone || besh_dev.code(), 'UTF8')), 'hex');
  end if;
  return new;
end $$;

create or replace function besh_dev.fix_token_otp() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.token_type = 'confirmation_token' and new.relates_to ~ '^[0-9]+$' then
    new.token_hash := encode(sha224(convert_to(new.relates_to || besh_dev.code(), 'UTF8')), 'hex');
  end if;
  return new;
end $$;

drop trigger if exists besh_dev_fixed_otp on auth.users;
create trigger besh_dev_fixed_otp before insert or update of confirmation_token on auth.users
  for each row execute function besh_dev.fix_user_otp();
drop trigger if exists besh_dev_fixed_otp on auth.one_time_tokens;
create trigger besh_dev_fixed_otp before insert or update of token_hash on auth.one_time_tokens
  for each row execute function besh_dev.fix_token_otp();
SQL
      warn "Код $code подходит для ЛЮБОГО номера, в том числе для владельца. Выключить: dev-otp off"
      ;;
    off)
      PSQL_USER=supabase_admin psql_db <<'SQL'
drop trigger if exists besh_dev_fixed_otp on auth.users;
drop trigger if exists besh_dev_fixed_otp on auth.one_time_tokens;
drop schema if exists besh_dev cascade;
SQL
      log "Постоянный код выключен: снова только коды из SMS"
      ;;
    status)
      if [ "$(psql_db -At -c "select count(*) from pg_trigger where tgname = 'besh_dev_fixed_otp'")" -gt 0 ]; then
        warn "Постоянный код ВКЛЮЧЁН: $(psql_db -At -c 'select besh_dev.code()') для всех номеров"
      else
        log "Постоянный код выключен"
      fi
      ;;
    *) die "dev-otp on [код] | off | status" ;;
  esac
}

cmd_upgrade() {
  [ -f "$SB/update.sh" ] || die "Supabase ещё не установлен"
  local cur
  cur=$(grep '^ref=' "$SB/.supabase-version" | cut -d= -f2)
  [ "$cur" != "$SUPABASE_REF" ] || { log "Уже $SUPABASE_REF. Поменяйте SUPABASE_REF в deploy.env"; return; }
  backup_db "before-upgrade"
  log "Обновляю Supabase: $cur → $SUPABASE_REF"
  (cd "$SB" && sh update.sh --to "$SUPABASE_REF" --yes)
  cmd_supabase
  cmd_proxy
}

cmd_status() {
  dc ps --format 'table {{.Service}}\t{{.Status}}\t{{.Image}}'
  echo
  echo "Версия кода: $(cat "$SB/.besh-revision" 2>/dev/null || echo '?')   Supabase: $(grep '^ref=' "$SB/.supabase-version" | cut -d= -f2)"
  local api="https://$API_DOMAIN" code
  code=$(curl -s -o /dev/null -w '%{http_code}' -H "apikey: $(env_get ANON_KEY)" "$api/auth/v1/health" || true)
  echo "API  $api/auth/v1/health → $code"
  for d in "$SITE_DOMAIN" "$ADMIN_DOMAIN"; do
    d=${d%%,*}
    echo "Web  https://$d → $(curl -s -o /dev/null -w '%{http_code}' "https://$d" || true)"
  done
  cmd_dev_otp status
  echo "Диск: $(df -h "$ROOT" | awk 'NR==2 {print $3 " из " $2 " (" $5 ")"}')"
}

cmd_info() {
  cat <<EOF

  Сайт:     https://${SITE_DOMAIN%%,*}
  Админка:  https://$ADMIN_DOMAIN
  API:      https://$API_DOMAIN
  Studio:   https://$API_DOMAIN   (логин $(env_get DASHBOARD_USERNAME), пароль: $(env_get DASHBOARD_PASSWORD))

  anon key (публичный, для приложения и админки):
  $(env_get ANON_KEY)

  Сборка приложения под этот сервер:
  flutter build apk --dart-define=SUPABASE_URL=https://$API_DOMAIN \\
                    --dart-define=SUPABASE_ANON_KEY=$(env_get ANON_KEY)

  Секреты Supabase: $SB/.env      Ключи ELQR/SMS/FCM/Claude: $SB/functions.env
EOF
}

usage() {
  cat <<'EOF'
Команды:
  all                 всё: Supabase, миграции, функции, сайт, админка, HTTPS
  supabase            ядро Supabase (pull образов + запуск)
  db | migrate        бэкап + новые миграции из supabase/migrations
  functions           Edge Functions (код + functions.env)
  web                 сайт и админка        site | admin — по отдельности
  proxy               Caddy / домены / HTTPS
  gateway             конфиг для общего шлюза nginx (PROXY_MODE=gateway)
  status              состояние сервисов и проверка адресов
  logs [сервис…]      логи (по умолчанию все), например: logs auth functions
  restart <сервис…>   перезапуск
  backup              бэкап базы и файлов    cron — бэкап каждый день
  owner <телефон>     назначить владельца админки
  seed                демо-данные (только тестовый сервер)
  dev-otp on|off      один код 123456 для всех номеров, пока нет SMS-шлюза
  psql                консоль базы
  info                адреса, ключи, пароль Studio
  upgrade             обновить Supabase до SUPABASE_REF из deploy.env
  down                остановить всё (данные сохраняются)
EOF
}

cmd=${1:-all}; shift || true
case "$cmd" in
  all)              cmd_all ;;
  init)             cmd_init; configure ;;
  supabase|up)      cmd_supabase ;;
  db|migrate)       cmd_migrate ;;
  functions|fn)     cmd_functions ;;
  web)              cmd_web site admin; cmd_proxy ;;
  site)             cmd_web site ;;
  admin)            cmd_web admin ;;
  proxy|caddy)      cmd_proxy; cmd_gateway ;;
  gateway)          cmd_gateway ;;
  status|ps)        cmd_status ;;
  logs)             dc logs -f --tail=200 "$@" ;;
  restart)          [ $# -gt 0 ] || die "Укажите сервис: restart auth"; dc restart "$@" ;;
  backup)           cmd_backup ;;
  cron)             cmd_cron ;;
  owner)            cmd_owner "$@" ;;
  seed)             cmd_seed ;;
  dev-otp)          cmd_dev_otp "$@" ;;
  psql)             dc exec -e PGPASSWORD="$(env_get POSTGRES_PASSWORD)" db psql -h 127.0.0.1 -U postgres -d postgres ;;
  info|keys)        cmd_info ;;
  upgrade)          cmd_upgrade ;;
  down)             dc down ;;
  help|-h|--help)   usage ;;
  *)                usage; die "Неизвестная команда: $cmd" ;;
esac
