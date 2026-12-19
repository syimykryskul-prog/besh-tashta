-- =====================================================================
-- Беш Ташта · 1/7 · Основа: схемы, перечисления, настройки, помощники
-- =====================================================================
-- Схема public  — то, что видно через API (PostgREST): таблицы и RPC.
-- Схема private — внутренние функции и триггеры. Через API её не видно,
--                 вызвать её функции напрямую из приложения нельзя.
-- Все суммы — в сомах, целые числа (bigint), как в прототипе.
-- Все «дни» (отчёты, напоминания) считаются по времени Бишкека.

create extension if not exists pgcrypto;

create schema if not exists private;
grant usage on schema private to anon, authenticated, service_role;

-- ---------------------------------------------------------------------
-- Перечисления (совпадают с enum-ами в lib/data/models.dart)
-- ---------------------------------------------------------------------
create type public.gender            as enum ('male', 'female', 'company');
create type public.app_lang          as enum ('ru', 'ky');
create type public.staff_role        as enum ('owner', 'editor', 'viewer');
create type public.member_status     as enum ('krasavchik', 'seitek', 'semetei', 'manas');
create type public.fund_category     as enum ('treatment', 'housing', 'food', 'study');
create type public.fund_status       as enum ('active', 'closed', 'removed');
create type public.close_reason      as enum ('goal_reached', 'admin');
create type public.remove_reason     as enum ('admin', 'complaints');
create type public.review_status     as enum ('pending', 'approved', 'rejected', 'need_info');
create type public.income_method     as enum ('elqr', 'receipt', 'items', 'auction', 'monthly', 'cash');
create type public.donation_status   as enum ('pending', 'confirmed', 'rejected');
create type public.payment_purpose   as enum ('donation', 'auction', 'monthly');
create type public.payment_status    as enum ('created', 'paid', 'failed', 'expired', 'cancelled');
create type public.item_kind         as enum ('clothes', 'shoes', 'food', 'medicine', 'school', 'furniture', 'tech', 'other');
create type public.item_condition    as enum ('new', 'used');
create type public.item_delivery     as enum ('drop_off', 'pickup');
create type public.offer_state       as enum ('pending', 'accepted', 'delivered', 'rejected');
create type public.skill             as enum ('doctor', 'lawyer', 'tutor', 'driver', 'other');
create type public.complaint_reason  as enum ('fraud', 'false_info', 'already_helped', 'other');
create type public.expense_kind      as enum ('payout', 'purchase', 'transport', 'rent', 'salary', 'bank_fee', 'other');
create type public.notification_kind as enum ('thanks', 'fundraiser', 'news', 'application', 'auction', 'moderation', 'reminder', 'system');
create type public.lot_status        as enum ('active', 'ended', 'paid', 'unpaid', 'cancelled');
create type public.attachment_kind   as enum ('photo', 'video', 'doc');
create type public.moderation_action as enum ('warn', 'block', 'unblock');

-- ---------------------------------------------------------------------
-- Настройки: пороги и правила, которые владелец может менять в админке
-- ---------------------------------------------------------------------
create table public.settings (
  key         text primary key,
  value       jsonb not null,
  description text not null default '',
  updated_at  timestamptz not null default now(),
  updated_by  uuid
);

insert into public.settings (key, value, description) values
  ('complaints_review_threshold', '100',  'Больше стольких жалоб — сбор уходит на проверку администратору'),
  ('complaints_remove_threshold', '1000', 'Больше стольких жалоб — сбор удаляется автоматически, деньги идут в фонд'),
  ('max_warnings',                '2',    'Сколько предупреждений до блокировки (следующее нарушение — блокировка)'),
  ('som_per_nan',                 '100',  'Сколько сом даёт 1 лепёшку (нан)'),
  ('donor_thresholds',            '{"seitek": 50000, "semetei": 200000, "manas": 1000000}', 'Статусы благотворителей: больше суммы (сом)'),
  ('volunteer_thresholds',        '{"seitek": 10, "semetei": 50, "manas": 200}',             'Статусы волонтёров: больше проектов'),
  ('min_donation',                '10',   'Минимальная сумма пожертвования, сом'),
  ('max_donation',                '10000000', 'Максимальная сумма одного платежа, сом'),
  ('payment_ttl_minutes',         '30',   'Сколько минут живёт неоплаченный QR ELQR'),
  ('auction_pay_hours',           '72',   'Сколько часов у победителя аукциона на оплату'),
  ('auction_antisnipe_minutes',   '2',    'Ставка в последние N минут продлевает торги на N минут (0 — выкл.)'),
  ('timezone',                    '"Asia/Bishkek"', 'Часовой пояс фонда для отчётов и напоминаний');

-- ---------------------------------------------------------------------
-- Чтение настроек
-- ---------------------------------------------------------------------
create function private.setting(k text) returns jsonb
language sql stable security definer set search_path = '' as $$
  select value from public.settings where key = k
$$;

create function private.setting_int(k text) returns bigint
language sql stable security definer set search_path = '' as $$
  select (value #>> '{}')::bigint from public.settings where key = k
$$;

create function private.tz() returns text
language sql stable security definer set search_path = '' as $$
  select coalesce((select value #>> '{}' from public.settings where key = 'timezone'), 'Asia/Bishkek')
$$;

-- Сегодня по Бишкеку.
create function private.today() returns date
language sql stable as $$ select (now() at time zone private.tz())::date $$;

-- Начало месяца по Бишкеку (как timestamptz).
create function private.month_start(t timestamptz default now()) returns timestamptz
language sql stable as $$
  select date_trunc('month', t at time zone private.tz()) at time zone private.tz()
$$;

-- ---------------------------------------------------------------------
-- Статусы (те же правила, что donorStatus/volunteerStatus в models.dart):
-- строго «больше» порога.
-- ---------------------------------------------------------------------
create function public.donor_status(total bigint) returns public.member_status
language sql stable security definer set search_path = '' as $$
  select case
    when total > (t->>'manas')::bigint   then 'manas'::public.member_status
    when total > (t->>'semetei')::bigint then 'semetei'
    when total > (t->>'seitek')::bigint  then 'seitek'
    else 'krasavchik'
  end
  from (select private.setting('donor_thresholds') as t) s
$$;

create function public.volunteer_status(projects int) returns public.member_status
language sql stable security definer set search_path = '' as $$
  select case
    when projects > (t->>'manas')::int   then 'manas'::public.member_status
    when projects > (t->>'semetei')::int then 'semetei'
    when projects > (t->>'seitek')::int  then 'seitek'
    else 'krasavchik'
  end
  from (select private.setting('volunteer_thresholds') as t) s
$$;

-- 100 сом = 1 лепёшка.
create function public.nan_for(som bigint) returns bigint
language sql stable security definer set search_path = '' as $$
  select som / greatest(private.setting_int('som_per_nan'), 1)
$$;

-- Русское склонение «лепёшка» (для текстов уведомлений).
create function private.lepeshka_word(n bigint) returns text
language sql immutable as $$
  select case
    when n % 10 = 1 and n % 100 <> 11 then 'лепёшка'
    when n % 10 between 2 and 4 and (n % 100 < 12 or n % 100 > 14) then 'лепёшки'
    else 'лепёшек'
  end
$$;

-- «12 345 сом»
create function private.som(n bigint) returns text
language sql immutable as $$
  select replace(to_char(n, 'FM999G999G999G999'), ',', ' ') || ' сом'
$$;

-- Только цифры номера телефона: «+996 700 000 001» → «996700000001».
create function public.phone_digits(p text) returns text
language sql immutable as $$ select regexp_replace(coalesce(p, ''), '\D', '', 'g') $$;

-- ---------------------------------------------------------------------
-- «Доверенный код»: триггеры-сторожа пропускают изменение счётчиков и
-- статусов, только если запрос идёт не от роли клиента. Серверные
-- функции (security definer) работают от владельца схемы, Edge Functions —
-- от service_role; прямые запросы приложения — от anon/authenticated.
-- ---------------------------------------------------------------------
create function private.is_trusted() returns boolean
language sql stable as $$ select current_user not in ('anon', 'authenticated') $$;

-- updated_at
create function private.touch() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;
