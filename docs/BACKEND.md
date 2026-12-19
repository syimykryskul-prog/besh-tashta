# Беш Ташта — бэкенд и админка

Один сервер на Supabase для приложения (Flutter) и веб-админки (`admin/`).
В этом документе: из чего состоит сервер, по каким правилам он работает, кто что может, как запустить.

## 1. Из чего состоит

```
supabase/
  migrations/                 база по шагам (применяются по порядку)
    …01_core.sql              перечисления, настройки, статусы, общие функции
    …02_tables.sql            таблицы и проверка прав сотрудника
    …03_logic.sql             триггеры и функции приложения (оплата, ставки, рейтинг…)
    …04_admin.sql             функции админки, отчёты, дашборд, журнал действий
    …05_rls.sql               права доступа (RLS) и привилегии
    …06_storage.sql           хранилище файлов: бакеты и права
    …07_jobs.sql              задачи по расписанию (pg_cron) и push (pg_net)
  functions/                  Edge Functions (Deno)
    send-sms/                 отправка кода входа через SMS-шлюз КР
    elqr-create/              создать платёж и QR ELQR
    elqr-webhook/             банк сообщает об оплате
    elqr-mock-pay/            «оплатить» без банка (только тестовый режим)
    ai-thanks/                благодарность после оплаты (Claude, иначе шаблон)
    ai-nickname/              псевдоним при первом входе (Claude, иначе шаблон)
    push-dispatch/            уведомление → FCM
  seed.sql                    демо-данные, как в прототипе
  tests/                      проверка миграций и логики на чистом Postgres
  config.toml                 настройки локального Supabase
admin/                        веб-админка (React + TypeScript + Vite)
```

Устройство:

```
Приложение (Flutter) ─┐                         ┌─ Элдик Банк (ELQR)
                      ├─ Supabase API ── Postgres (таблицы, правила, RLS, cron)
Админка (React) ──────┘        │                └─ pg_net → push-dispatch → FCM
                               └─ Edge Functions ─ SMS-шлюз, Claude API
```

Главное правило: **деньги, статусы и счётчики меняет только сервер**. Приложение и админка не пишут `collected`, `total_donated`, `status` и т.п. напрямую: они вызывают функции (RPC), которые проверяют права и правила. Триггеры-сторожа отклоняют попытку подделки, даже если клиент обойдёт интерфейс.

## 2. Таблицы

| Таблица | Что хранит | Кто пишет |
|---|---|---|
| `profiles` | пользователь: имя, псевдоним, пол/компания, ИНН, язык; счётчики `total_donated`, `volunteer_projects`, `nan_spent`, `warnings`, `blocked` | создаётся при первом входе; свои поля — сам; счётчики — сервер |
| `staff` | сотрудники и права: `owner` / `editor` / `viewer` | владелец через RPC |
| `applications` | заявки нуждающихся | нуждающийся; решение — админ |
| `fundraisers` | сборы; `collected`, `donors_count`, `paid_out`, `complaints_count`, `status` | админ (описание); счётчики — сервер |
| `budget_lines`, `fundraiser_needs` | смета и нужные вещи | админ |
| `payout_details` | реквизиты для выплаты по сбору | нуждающийся или админ; проверка — админ |
| `fundraiser_reports` | публичный отчёт по сбору (фото, чеки, видео) | админ |
| `payments` | платёж ELQR: сумма, QR, срок, статус | сервер |
| `donations` | **журнал прихода**: все поступления (ELQR, чек, вещи, аукцион, ежемесячно, наличные) | сервер; чек — пользователь (на проверку) |
| `expenses` | расходы фонда (выплаты и прочие) | админ |
| `comments`, `complaints` | комментарии и жалобы (1 жалоба от человека на сбор) | пользователь |
| `item_offers`, `service_offers`, `volunteer_claims` | вещи, помощь делом, участие волонтёра | пользователь; решение — админ |
| `subscriptions` | ежемесячная помощь: сумма и день | пользователь через RPC |
| `auction_lots`, `bids` | аукцион добра | лоты — админ; ставки — через RPC |
| `partners`, `redemptions`, `drop_points` | партнёры, обмен лепёшек, пункты приёма | админ; обмен — пользователь через RPC |
| `news`, `notifications`, `notification_reads`, `push_tokens` | новости, уведомления (`user_id = null` — всем), прочтения, устройства | админ / сервер / пользователь |
| `attachments` | фото, видео, документы — ровно к одной записи | автор или админ |
| `moderation_events`, `audit_log` | журнал модерации и всех действий сотрудников | сервер |
| `settings` | пороги и правила (меняет владелец) | владелец через RPC |

Суммы — целые сомы. Дни в отчётах и напоминаниях — по времени Бишкека (`settings.timezone`).

## 3. Правила (то же, что в прототипе, но на сервере)

Все числа — в `settings`, владелец меняет их в админке без программиста.

**Статусы** (строго «больше» порога, как `donorStatus` в `models.dart`):
- благотворитель по `total_donated`: Красавчик/Красавица → Сейтек (> 50 000) → Семетей (> 200 000) → Манас (> 1 000 000);
- волонтёр по `volunteer_projects`: → Сейтек (> 10) → Семетей (> 50) → Манас (> 200).

**Лепёшки (нан)**: баланс = `total_donated / 100 − nan_spent`. Обмен у партнёра — `redeem()`: проверяет баланс под блокировкой строки и выдаёт код для кассира.

**Сбор закрывается сам**, когда `collected ≥ goal`: статус `closed`, причина `goal_reached`, всем помогавшим и нуждающемуся — уведомление. Админ может закрыть вручную, вернуть закрытый вручную, изменить цель (если цель выросла — сбор снова открывается).

**Жалобы**: одна от пользователя на сбор (уникальный ключ). Больше 100 — сбор «на проверке» и сотрудникам приходит уведомление. Больше 1000 — сбор удаляется автоматически. При удалении (авто или админом): статус `removed`, в общий фонд переходит невыплаченный остаток (`collected − paid_out`), открытые QR отменяются, подписки и лоты переключаются на общий фонд. Админ может признать жалобы необоснованными — счётчик обнуляется.

**Модерация**: 2 предупреждения; следующее нарушение — блокировка (можно заблокировать и сразу). Разблокировка обнуляет предупреждения. Заблокированный может только смотреть: не может платить, ставить, комментировать, жаловаться, подавать заявки, теряет доступ к кабинету. Владельца модерировать нельзя; сотрудника — только владелец.

**Рейтинг** `rating(kind, period, segment)`: благотворители по сумме или волонтёры по проектам; за месяц или за всё время; разрезы: все, мужчины, женщины, компании. Анонимные пожертвования идут в статус и лепёшки человека, но не в публичный рейтинг. Скрыл имя (`show_name = false`) — в рейтинге и комментариях виден псевдоним. Заблокированных в рейтинге нет.

**Аукцион**: ставка — не меньше старта, дальше — текущая + шаг; ставка в последние 2 минуты продлевает торги на 2 минуты (`auction_antisnipe_minutes`, 0 — выкл.). Прошлому лидеру — «вашу ставку перебили». По окончании (cron или админ досрочно) победителю — уведомление и 72 часа на оплату; не оплатил — лот «не оплачен», сотрудникам — уведомление. Оплата идёт в выбранный сбор или фонд, в рейтинг и лепёшки победителя.

## 4. Сценарии

### Оплата ELQR
1. Приложение: `POST /functions/v1/elqr-create {purpose, amount, fundraiser_id, anonymous}`.
2. Функция вызывает `create_payment()` **от имени пользователя**: проверка входа, блокировки, суммы (10 – 10 000 000), что сбор активен / лот выиграл именно он / подписка включена.
3. Функция создаёт QR в банке и возвращает `{payment_id, qr, pay_url, expires_at}` (QR живёт 30 минут). На iOS `pay_url` открывать во внешнем браузере.
4. Пока QR открыт, сбор показывает «сейчас помогают N» (`helping_now()`).
5. Банк вызывает `elqr-webhook` → проверка подписи → `payment_succeeded()`: платёж `paid`, строка в `donations` (`confirmed`). Повторный вебхук ничего не меняет. Если сумма не совпала — платёж `failed`, деньги разбирает бухгалтер.
6. Триггер поступления: `collected += сумма`, `donors_count += 1`, у пользователя `total_donated += сумма` и `last_amount`, уведомление «Рахмат! … +N лепёшек», при достижении цели — закрытие сбора.
7. Экран благодарности: `ai-thanks` → короткий текст на языке пользователя.

Если сбор удалили, пока человек платил, деньги засчитываются в общий фонд.

### Перевод с чеком
Пользователь вставляет в `donations` строку `method = 'receipt'` и прикрепляет фото чека (`private/<uid>/receipts/…`). Сторож делает её `pending`. Админ во вкладке «Проверка → Чеки» засчитывает (можно исправить сумму по чеку) или отклоняет с причиной.

### Заявка нуждающегося
1. Нуждающийся создаёт `applications` и загружает документы, фото и видео в `private/<uid>/applications/<id>/…`.
2. Админ: одобрить (создаётся сбор, можно поправить название, цель, историю, срочность) / «дослать документы» (заявитель правит заявку, и она снова «на проверке») / отклонить с причиной. Заявитель получает уведомление.
3. Новый сбор → всем уведомление «Новый сбор».
4. Нуждающийся присылает реквизиты (`payout_details`), админ подтверждает. У сбора одни действующие реквизиты.
5. Выплаты — расход «выплата по сбору» (или отчёт с суммой), видно в `paid_out` и в отчёте.

### Вещи, волонтёры, помощь делом
- Вещь: админ принимает и оценивает → оценка = поступление `items` (рейтинг + лепёшки) → «получено». Отклонил принятую вещь — оценка списывается.
- Волонтёр: «я участвовал в проекте» → админ подтверждает → `volunteer_projects + 1`.
- Помощь делом (врач, юрист…): админ принимает, человек получает отметку «волонтёр».

### Ежемесячная помощь
`set_subscription(amount, day 1–28)`. Каждый день в 09:00 по Бишкеку cron шлёт напоминание тем, у кого сегодня их день (один раз в день). Из уведомления приложение вызывает `elqr-create {purpose: "monthly"}`.

### Уведомления и push
Любая запись в `notifications` (личная или `user_id = null` — всем) → триггер → `push-dispatch` → FCM. Личные — на все устройства пользователя на его языке (`title_ky`/`body_ky`). Рассылки — в темы `all_ru` и `all_ky`: приложение подписывается на тему своего языка. Отключившиеся токены удаляются сами.

## 5. Права

| Действие | Гость | Пользователь | Только просмотр | Изменение | Владелец |
|---|---|---|---|---|---|
| Сборы, новости, лоты, рейтинг, партнёры | ✓ | ✓ | ✓ | ✓ | ✓ |
| Платить, ставить, комментировать, жаловаться, подавать заявки | | ✓ (не заблокирован) | | | |
| Видеть телефоны, заявки, чеки, расходы, журнал | | только своё | ✓ | ✓ | ✓ |
| Проверка, сборы, отчёты, расходы, новости, аукцион, модерация | | | | ✓ | ✓ |
| Сотрудники, настройки, отмена засчитанных денег | | | | | ✓ |

Должен оставаться хотя бы один владелец. Права проверяются в базе (RLS + проверки в функциях), а не только в интерфейсе.

## 6. API

Ошибки функций: текст начинается с кода — `too_low: минимальная ставка 46 000 сом`. Коды: `auth_required`, `blocked`, `forbidden`, `not_found`, `invalid`, `too_low`, `ended`, `fundraiser_closed`, `not_enough_nan`, `already_paid`, `conflict`. Приложение показывает свой перевод по коду.

**Для приложения (RPC):**
`me()` · `unread_count()` · `mark_notifications_read(ids?)` · `rating(kind, period, segment, limit)` · `helping_now(fundraiser)` · `create_payment(...)` (через `elqr-create`) · `place_bid(lot, amount)` · `redeem(partner)` · `delete_comment(id)` · `set_subscription(amount, day, fundraiser?)` · `cancel_subscription()`.

**Чтение для приложения:** `fundraisers` (сортировка: `urgent`, `created_at`, `progress`), `budget_lines`, `fundraiser_needs`, `fundraiser_reports` + `attachments`, `comments_feed`, `bids_feed`, `public_profiles`, `auction_lots`, `news`, `notifications`, `partners`, `drop_points`, `settings`.

**Запись из приложения напрямую:** свои поля `profiles`; `applications`, `payout_details`, `comments`, `complaints`, `item_offers`, `service_offers`, `volunteer_claims`, `donations` (только чек), `attachments`, `push_tokens`, `notification_reads`.

**Для админки (RPC):** `admin_dashboard`, `admin_queue_counts`, `admin_report(from, to, scope, fundraiser)`, `review_application`, `review_payout_details`, `review_receipt`, `cancel_donation`, `admin_add_income`, `review_volunteer_claim`, `review_service_offer`, `accept_item` / `deliver_item` / `reject_item`, `close_fundraiser` / `reopen_fundraiser` / `set_fundraiser_goal` / `admin_remove_fundraiser` / `clear_complaints`, `add_fundraiser_report`, `warn_user` / `block_user` / `unblock_user`, `find_user_by_phone`, `set_staff` / `remove_staff`, `finish_lot` / `cancel_lot`, `broadcast`, `update_setting`.

**Только сервер:** `payment_succeeded`, `payment_failed`.

**Edge Functions:**

| Функция | Вход | Ответ |
|---|---|---|
| `elqr-create` | `{purpose, amount?, fundraiser_id?, lot_id?, anonymous?}` | `{payment_id, amount, qr, pay_url, expires_at}` |
| `elqr-webhook` | уведомление банка (подпись `X-Signature`) | `{ok}` |
| `elqr-mock-pay` | `{payment_id}` (только `ELQR_MODE=mock`) | `{ok, donation_id}` |
| `ai-thanks` | `{amount, fundraiser_id?, lang}` | `{text, source: "ai" \| "template"}` |
| `ai-nickname` | `{gender}` | `{nicknames: [...], source}` |
| `push-dispatch` | `{notification_id}` (заголовок `x-push-secret`) | `{ok, sent}` |
| `send-sms` | хук Supabase Auth | `{}` |

## 7. Файлы

| Бакет | Путь | Видно |
|---|---|---|
| `public` | `fundraisers/<id>/`, `reports/<fundraiser_id>/`, `lots/<id>/`, `news/<id>/`, `partners/<id>/` | всем (пишут сотрудники) |
| `public` | `avatars/<user_id>/` | всем (пишет сам пользователь) |
| `private` | `<user_id>/applications/<id>/`, `<user_id>/receipts/<id>/`, `<user_id>/items/<id>/`, `<user_id>/volunteer/<id>/` | автору и сотрудникам (временные ссылки) |
| `private` | `staff/expenses/<id>/` | сотрудникам |

После загрузки файл записывается в `attachments` (привязка ровно к одной записи). Лимиты: 200 МБ в `public` (видео отчётов), 100 МБ в `private`; форматы — фото, видео mp4/mov, PDF.

## 8. По расписанию (pg_cron)

- **Каждую минуту** `private.tick()`: завершает торги, у которых вышло время; помечает просроченные QR; публикует отложенные новости; помечает неоплаченные лоты.
- **Каждый день в 09:00 по Бишкеку** `private.daily()`: напоминания о ежемесячной помощи.

## 9. Запуск

### Локально (нужны Docker и Supabase CLI)
```
supabase start                 # поднимет Postgres, API, Storage, Studio; применит миграции и seed
supabase functions serve --env-file supabase/functions/.env
cd admin && cp .env.example .env   # вписать API URL и anon key из `supabase start`
npm install && npm run dev     # http://localhost:5173
```
Вход в админку: `+996 700 000 001`, код `123456` (владелец). Ещё: `555 123 456` — «изменение», `777 654 321` — «только просмотр».

### Боевой проект
1. Создать проект Supabase (регион — ближайший к КР, например Франкфурт). `supabase link`, `supabase db push`. Seed на боевую базу **не** применять.
2. Создать владельца: войти в приложение своим номером, затем один раз в SQL-редакторе: `insert into staff (user_id, role) select id, 'owner' from profiles where phone = '996…';`
3. Секреты функций: `supabase secrets set --env-file supabase/functions/.env` (образец — `supabase/functions/.env.example`), `supabase functions deploy`.
4. Push: в Vault создать `push_dispatch_url` и `push_dispatch_secret` (команды — в `07_jobs.sql`).
5. Включить расширения `pg_cron` и `pg_net` (Dashboard → Database → Extensions) до `db push` или выполнить `07_jobs.sql` ещё раз.
6. Auth: вход по телефону; хук Send SMS → функция `send-sms`.
7. Админка: `npm run build`, папку `admin/dist` выложить на любой статический хостинг (Netlify, Vercel, Cloudflare Pages) с переменными `VITE_SUPABASE_URL` и `VITE_SUPABASE_ANON_KEY`. Все пути отдавать на `index.html`.

## 10. Проверка

```
supabase/tests/run.sh
```
Нужен только Postgres 15+ (Docker не нужен): скрипт поднимает временную базу, применяет заглушку Supabase (`tests/supabase_stub.sql`), все миграции и seed, затем прогоняет 17 блоков сценариев из `tests/logic_test.sql` от имени гостя, пользователя, сотрудников и сервера: подделка денег и статусов, оплата и повторный вебхук, автозакрытие, пороги жалоб, модерация, аукцион, заявки, чеки, вещи, волонтёры, лепёшки, сотрудники, отчёты, уведомления, cron.

Edge Functions: `npx deno check supabase/functions/*/index.ts`. Админка: `cd admin && npm run build`.

## 11. Что нужно уточнить при подключении

- **ELQR / Элдик Банк** (`functions/_shared/elqr.ts`): адрес API, поля запроса, единицы суммы (сом или тыйын), формат и заголовок подписи вебхука — по документации банка после договора. Остальной код от этого не зависит. До договора работает режим `ELQR_MODE=mock`.
- **SMS** (`functions/send-sms`): реализован шлюз SMSPRO (Nikita) — формат XML и коды ответа сверить с провайдером; можно заменить на другой шлюз в одном месте.
- **ИИ**: без `ANTHROPIC_API_KEY` благодарности и псевдонимы берутся из шаблонов. Модель задаётся `ANTHROPIC_MODEL`.

## 12. Подключение приложения (следующий шаг)

Состояние из `lib/data/store.dart` и `session.dart` переносится так:

| В прототипе | На сервере |
|---|---|
| `Session.user`, вход «любой код» | Supabase Auth по телефону, `me()` |
| `Store.fundraisers`, `removed` | `fundraisers` (удалённые видит только админ) |
| `Store.donate()`, `donated`, `lastAmount` | `elqr-create` → вебхук; `me().total_donated`, `last_amount` |
| `Store.beshTashta`, `redeem()` | `me().nan_balance`, `redeem()` |
| `Store.addComplaint()`, `myComplaints` | `insert into complaints` (уникальность — в базе) |
| `Store.moderation`, `warnUser`, `blockUser` | `profiles.warnings/blocked`, `warn_user()` / `block_user()` |
| `Store.placeBid()`, `finishAuction()`, `payAuction()` | `place_bid()`, `finish_lot()`, `elqr-create {purpose: auction}` |
| `Store.incomes`, `expenses`, `buildReport()` | `donations`, `expenses`, `admin_report()` |
| `Store.comments` | `comments_feed`, `insert into comments`, `delete_comment()` |
| `Store.subscription`, `remindIfDue()` | `set_subscription()`, cron `daily()` |
| `Store.notifications`, `unread` | `notifications`, `unread_count()`, `mark_notifications_read()` |
| `ai_thanks.dart`, `ai_names.dart` | `ai-thanks`, `ai-nickname` |
| `Store.admins`, `Session.adminRole` | `staff`, `me().staff_role` |

Пакеты для Flutter: `supabase_flutter`, `firebase_messaging`.
