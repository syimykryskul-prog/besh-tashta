# Деплой на свой сервер (Docker)

Весь сервер «Беш Ташта» поднимается одной командой: self-hosted Supabase (база, вход по SMS, файлы, realtime, Edge Functions, Studio), сайт, админка и HTTPS.

```
                    ┌── beshtashta.kg ─────────► site    (nginx, website/)
Интернет ─► Caddy ──┼── admin.beshtashta.kg ───► admin   (nginx, сборка admin/)
  80/443   (HTTPS)  └── api.beshtashta.kg ─────► Supabase: api-gw → auth, rest, realtime,
                                                 storage, functions; Studio под паролем
```

Снаружи открыты только порты 80 и 443. База и шлюз API слушают только внутри сервера.

## Что нужно

- Сервер Ubuntu 22.04+ / Debian 12+, от 4 ГБ RAM (лучше 8), 40+ ГБ диска; вход по SSH-ключу.
- Три DNS-записи A на IP сервера: сайт, админка, API.
- На вашем компьютере: `bash`, `ssh`, `rsync`. Docker локально не нужен: образы собираются на сервере.

## Первый запуск

```bash
cp deploy/deploy.env.example deploy/deploy.env    # вписать SERVER, домены, почту
./deploy/deploy.sh setup                           # Docker и папки на сервере (один раз)
./deploy/deploy.sh                                 # всё целиком
```

При первом `deploy.sh` сервер сам:
1. скачивает self-hosted Supabase версии `SUPABASE_REF`;
2. создаёт секреты: пароль базы, JWT, ключи API, пароль Studio, секреты хука SMS и push (`<REMOTE_DIR>/supabase/.env`, хранятся только на сервере);
3. запускает Supabase и ждёт, пока все сервисы станут healthy;
4. применяет миграции из `supabase/migrations`;
5. собирает сайт и админку и получает сертификаты Let's Encrypt.

В конце выводятся адреса, anon key и пароль Studio. Ещё раз их можно посмотреть так: `./deploy/deploy.sh info`.

Потом:

```bash
# ключи ELQR, SMS-шлюза, FCM, Claude (образец: supabase/functions/.env.example)
cp supabase/functions/.env.example supabase/functions/.env   # заполнить
./deploy/deploy.sh secrets

# войти в админку своим номером, затем назначить себя владельцем:
./deploy/deploy.sh owner 996700000001

./deploy/deploy.sh cron        # ежедневный бэкап базы и файлов
```

Пока `SMS_PROVIDER=log`, коды входа не отправляются, а пишутся в лог: `./deploy/deploy.sh logs functions`.

Чтобы на время тестов входить с кодом **123456 на любом номере**: `./deploy/deploy.sh dev-otp on` (другой код: `dev-otp on 654321`), выключить: `dev-otp off`, проверить: `dev-otp status` (виден и в `status`). Триггеры подменяют хэш кода в `auth.users` и `auth.one_time_tokens`; это не миграция, в боевую схему не попадает. Пока включено, войти можно в любой аккаунт, в том числе владельца, и код в SMS/логе не действует — **выключите до запуска для людей и до подключения SMS-шлюза**.

## Частичный деплой и обновление

Каждая команда сначала заливает свежий код, потом обновляет только свою часть:

| Команда | Что обновляет |
|---|---|
| `./deploy/deploy.sh` (`all`) | всё |
| `admin` | только админку (сборка + перезапуск без простоя остальных) |
| `site` | только сайт-лендинг |
| `web` | сайт и админку |
| `functions` | Edge Functions (код и `functions.env`) |
| `secrets` | залить `supabase/functions/.env` на сервер и перезапустить функции |
| `db` | новые миграции (перед ними — бэкап базы) |
| `proxy` | Caddyfile, домены, HTTPS |
| `supabase` | ядро Supabase: скачать образы и перезапустить изменившиеся |
| `upgrade` | новая версия Supabase: сменить `SUPABASE_REF` в `deploy.env`, затем эта команда |

Обслуживание (код не заливается):

| Команда | |
|---|---|
| `status` | контейнеры, версия кода, проверка адресов, место на диске |
| `logs [сервис…]` | логи, например `logs auth functions` |
| `restart <сервис…>` | перезапуск |
| `backup` | бэкап базы (`pg_dump`) и файлов Storage в `<REMOTE_DIR>/backups` |
| `owner <телефон>` | назначить владельца админки |
| `psql` | консоль базы |
| `info` | адреса, ключи, пароль Studio |
| `seed` | демо-данные. Только для тестового сервера! |
| `dev-otp on\|off` | код 123456 для всех номеров (пока нет SMS-шлюза) |
| `down` | остановить всё (данные остаются) |

Откат кода: `git checkout <коммит>` и та же команда (например `./deploy/deploy.sh admin`). Миграции назад не откатываются: для этого есть бэкап `db-…-before-migrate.dump`.

Запуск прямо на сервере: `LOCAL=1 ./deploy/deploy.sh <команда>` из клона репозитория (или `<REMOTE_DIR>/app/deploy/server.sh <команда>`).

## Сервер, где 80/443 уже занят (PROXY_MODE=gateway)

Если на сервере уже есть общий nginx-шлюз (так на 2.29.217.248: `cafeos-gateway-1`, сеть `edge`), наш Caddy портов не открывает:

```
Интернет ─► cafeos-gateway (nginx, 80/443) ─► besh-caddy (сеть edge) ─► site / admin / Supabase
```

- Caddy получает сертификаты Let's Encrypt сам (HTTP-01: шлюз пересылает порт 80 наших доменов в Caddy) и хранит их в томе `besh_caddy_data`.
- Шлюз монтирует этот том и отдаёт сертификаты на 443. Конфиг для шлюза пишет `./deploy/deploy.sh gateway` в `/opt/besh-tashta/gateway/sites/`: проверка `nginx -t`, мягкий `reload`, при ошибке — откат.
- Продлённые сертификаты шлюз подхватывает при `gateway` (команда `cron` добавляет её на каждый день).

Подключение шлюза — один раз, уже сделано на 2.29.217.248: в `/srv/cafe/docker-compose.override.yml` (бэкап: `docker-compose.override.yml.bak-before-besh`) добавлены `/opt/besh-tashta/gateway/besh.conf` → `/etc/nginx/conf.d/besh.conf`, `/opt/besh-tashta/gateway/sites` → `/etc/nginx/besh`, том `besh_caddy_data` → `/etc/besh-certs`; затем `cd /srv/cafe && docker compose up -d --no-deps --no-build gateway`.

Смена доменов: поменять `*_DOMAIN` в `deploy.env`, затем `./deploy/deploy.sh` (админка пересоберётся с новым адресом API, Caddy получит сертификаты, шлюз — новый конфиг). Мобильное приложение пересобрать с новым `SUPABASE_URL`.

## Миграции

Применяются по порядку, каждая в своей транзакции. Применённые записываются в `supabase_migrations.schema_migrations` (та же таблица, что у Supabase CLI). Если миграция падает, её изменения откатываются, а деплой останавливается. Новая миграция — новый файл `supabase/migrations/<дата>_<имя>.sql`, затем `./deploy/deploy.sh db`. Уже применённые файлы не редактируйте.

Таблицы в `public` после миграций закрыты для API, пока не выданы права (`grant`): так настроен self-hosted Supabase. Новым таблицам нужны `grant` и RLS, как в `05_rls.sql`.

## Файлы на сервере

```
/opt/besh-tashta/
  app/                      код (заливается при каждом деплое)
  supabase/
    .env                    секреты Supabase и настройки (создаётся один раз)
    functions.env           ключи ELQR / SMS / FCM / Claude
    docker-compose.yml      официальный, из SUPABASE_REF
    docker-compose.override.yml   наш (копия deploy/docker-compose.override.yml)
    volumes/db/data         база
    volumes/storage         загруженные файлы
    volumes/functions       Edge Functions (копия supabase/functions)
  backups/                  db-*.dump, storage-*.tgz
```

Восстановить базу из бэкапа (на сервере, сервисы остановлены, кроме `db`):

```bash
cd /opt/besh-tashta/supabase
docker compose exec -T db pg_restore -h 127.0.0.1 -U supabase_admin -d postgres --clean --if-exists < ../backups/db-….dump
```

## Приложение

Мобильное приложение собирается локально под адрес сервера (команда с ключом — в `./deploy/deploy.sh info`):

```bash
flutter build apk --dart-define=SUPABASE_URL=https://api.beshtashta.kg --dart-define=SUPABASE_ANON_KEY=…
```

## Файлы деплоя

- `deploy/deploy.sh`: запуск с вашего компьютера (rsync + ssh).
- `deploy/server.sh`: вся работа на сервере.
- `deploy/docker-compose.override.yml`: наши сервисы и настройки поверх Supabase (SMS-хук, лимит файлов 200 МБ, закрытые порты, сайт, админка, Caddy).
- `deploy/caddy/Caddyfile`: домены и HTTPS.
- `admin/Dockerfile`, `website/Dockerfile`: образы админки и сайта.
