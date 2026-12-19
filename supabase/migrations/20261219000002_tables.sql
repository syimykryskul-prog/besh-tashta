-- =====================================================================
-- Беш Ташта · 2/7 · Таблицы
-- =====================================================================
-- Счётчики (collected, donors_count, complaints_count, total_donated…)
-- хранятся в строках, чтобы списки и рейтинг читались быстро. Менять их
-- могут только серверные функции (см. триггеры-сторожа в 3/7).

-- ---------------------------------------------------------------------
-- Пользователи
-- ---------------------------------------------------------------------
create table public.profiles (
  id                 uuid primary key references auth.users (id) on delete cascade,
  phone              text unique,                       -- только цифры: 996700000001
  name               text not null default '' check (char_length(name) <= 80),
  nickname           text check (char_length(nickname) <= 40), -- псевдоним (ИИ или свой)
  city               text not null default '' check (char_length(city) <= 60),
  gender             public.gender not null default 'male',
  about              text not null default '' check (char_length(about) <= 500),
  avatar_path        text,                              -- storage: public/avatars/<id>/...
  inn                text check (inn is null or inn ~ '^\d{14}$'),
  contact_person     text check (char_length(contact_person) <= 80),
  is_donor           boolean not null default true,
  is_volunteer       boolean not null default false,
  is_needy           boolean not null default false,
  show_name          boolean not null default true,     -- false — в рейтинге и комментариях псевдоним
  lang               public.app_lang not null default 'ru',
  onboarded          boolean not null default false,    -- заполнил профиль после первого входа

  -- считает сервер
  total_donated      bigint not null default 0 check (total_donated >= 0),
  volunteer_projects int    not null default 0 check (volunteer_projects >= 0),
  nan_spent          bigint not null default 0 check (nan_spent >= 0),
  warnings           smallint not null default 0 check (warnings >= 0),
  blocked            boolean not null default false,
  blocked_at         timestamptz,
  blocked_reason     text,
  last_amount        bigint,                            -- прошлая сумма помощи (помощь в 2 нажатия)

  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),

  -- Компания обязана указать ИНН (14 цифр) — проверяется, когда профиль заполнен.
  constraint company_needs_inn check (gender <> 'company' or not onboarded or inn is not null)
);
create index profiles_rating_idx on public.profiles (total_donated desc) where not blocked;
create index profiles_volunteer_idx on public.profiles (volunteer_projects desc) where not blocked;

-- Сотрудники фонда и их права в кабинете.
create table public.staff (
  user_id    uuid primary key references public.profiles (id) on delete cascade,
  role       public.staff_role not null,
  added_by   uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Журнал модерации: предупреждения, блокировки, разблокировки.
create table public.moderation_events (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.profiles (id) on delete cascade,
  action     public.moderation_action not null,
  reason     text not null default '',
  warnings_after smallint not null,
  by_user    uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now()
);
create index on public.moderation_events (user_id, created_at desc);

-- ---------------------------------------------------------------------
-- Заявки нуждающихся → сборы
-- ---------------------------------------------------------------------
create table public.applications (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade,
  full_name     text not null check (char_length(full_name) between 2 and 120),
  age           int check (age between 0 and 130),
  city          text not null check (char_length(city) between 2 and 60),
  category      public.fund_category not null,
  story         text not null check (char_length(story) between 20 and 5000),
  goal          bigint not null check (goal between 1000 and 100000000),
  contact_phone text not null default '',
  status        public.review_status not null default 'pending',
  admin_note    text not null default '',                -- что дослать / почему отказ
  reviewed_by   uuid references public.profiles (id) on delete set null,
  reviewed_at   timestamptz,
  fundraiser_id uuid,                                    -- созданный сбор (после одобрения)
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index on public.applications (status, created_at);
create index on public.applications (user_id);

create table public.fundraisers (
  id               uuid primary key default gen_random_uuid(),
  title            text not null check (char_length(title) between 2 and 120), -- «Айбек, 7 лет»
  title_ky         text,
  city             text not null,
  category         public.fund_category not null,
  story            text not null default '',
  story_ky         text,
  goal             bigint not null check (goal > 0),
  urgent           boolean not null default false,
  cover_path       text,                                 -- storage: public/fundraisers/<id>/...
  lat              double precision,
  lng              double precision,
  beneficiary_id   uuid references public.profiles (id) on delete set null, -- нуждающийся
  application_id   uuid references public.applications (id) on delete set null,

  -- считает сервер
  collected        bigint not null default 0 check (collected >= 0),
  donors_count     int    not null default 0,
  paid_out         bigint not null default 0,            -- сумма расходов «выплата» по сбору
  complaints_count int    not null default 0,
  under_review     boolean not null default false,       -- жалоб больше порога
  status           public.fund_status not null default 'active',
  close_reason     public.close_reason,
  closed_at        timestamptz,
  closed_by        uuid references public.profiles (id) on delete set null,
  removed_reason   public.remove_reason,
  removed_at       timestamptz,
  removed_by       uuid references public.profiles (id) on delete set null,
  moved_to_fund    bigint not null default 0,            -- сколько ушло в общий фонд при удалении
  progress         numeric generated always as (least(collected::numeric / goal, 1)) stored, -- для «почти собраны»

  created_by       uuid references public.profiles (id) on delete set null,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
create index on public.fundraisers (status, urgent desc, created_at desc);
create index on public.fundraisers (under_review) where under_review;

alter table public.applications
  add constraint applications_fundraiser_fk
  foreign key (fundraiser_id) references public.fundraisers (id) on delete set null;

-- Смета: на что пойдут деньги.
create table public.budget_lines (
  id            uuid primary key default gen_random_uuid(),
  fundraiser_id uuid not null references public.fundraisers (id) on delete cascade,
  title         text not null,
  title_ky      text,
  amount        bigint not null check (amount > 0),
  position      int not null default 0
);
create index on public.budget_lines (fundraiser_id, position);

-- Какие вещи нужны (кроме денег).
create table public.fundraiser_needs (
  fundraiser_id uuid not null references public.fundraisers (id) on delete cascade,
  kind          public.item_kind not null,
  primary key (fundraiser_id, kind)
);

-- Реквизиты для выплаты по сбору (вкладка «Реквизиты» в проверке).
create table public.payout_details (
  id            uuid primary key default gen_random_uuid(),
  fundraiser_id uuid not null references public.fundraisers (id) on delete cascade,
  submitted_by  uuid references public.profiles (id) on delete set null,
  bank          text not null,
  account       text not null,
  holder_name   text not null,
  note          text not null default '',
  status        public.review_status not null default 'pending',
  admin_note    text not null default '',
  reviewed_by   uuid references public.profiles (id) on delete set null,
  reviewed_at   timestamptz,
  created_at    timestamptz not null default now()
);
-- У сбора одни действующие реквизиты.
create unique index payout_details_one_approved on public.payout_details (fundraiser_id) where status = 'approved';
create index on public.payout_details (status, created_at);

-- Расходы фонда: выплаты по сборам и прочие. Добавляет администратор.
create table public.expenses (
  id            uuid primary key default gen_random_uuid(),
  kind          public.expense_kind not null,
  amount        bigint not null check (amount > 0),
  note          text not null default '',
  fundraiser_id uuid references public.fundraisers (id) on delete set null, -- null — общий фонд
  spent_at      timestamptz not null default now(),
  created_by    uuid references public.profiles (id) on delete set null default auth.uid(),
  created_at    timestamptz not null default now()
);
create index on public.expenses (spent_at desc);
create index on public.expenses (fundraiser_id);

-- Отчёт по сбору (публичный): на что потрачены деньги, с фото и чеками.
create table public.fundraiser_reports (
  id            uuid primary key default gen_random_uuid(),
  fundraiser_id uuid not null references public.fundraisers (id) on delete cascade,
  text          text not null,
  text_ky       text,
  amount        bigint not null default 0 check (amount >= 0),
  expense_id    uuid references public.expenses (id) on delete set null,
  created_by    uuid references public.profiles (id) on delete set null default auth.uid(),
  created_at    timestamptz not null default now()
);
create index on public.fundraiser_reports (fundraiser_id, created_at);

-- Комментарии к сборам.
create table public.comments (
  id            uuid primary key default gen_random_uuid(),
  fundraiser_id uuid not null references public.fundraisers (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade default auth.uid(),
  text          text not null check (char_length(btrim(text)) between 1 and 1000),
  deleted_at    timestamptz,
  deleted_by    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now()
);
create index on public.comments (fundraiser_id, created_at desc) where deleted_at is null;

-- Жалобы: одна от пользователя на сбор.
create table public.complaints (
  id            uuid primary key default gen_random_uuid(),
  fundraiser_id uuid not null references public.fundraisers (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade default auth.uid(),
  reason        public.complaint_reason not null,
  comment       text not null default '' check (char_length(comment) <= 1000),
  resolved      boolean not null default false,
  resolved_by   uuid references public.profiles (id) on delete set null,
  resolved_at   timestamptz,
  created_at    timestamptz not null default now(),
  unique (fundraiser_id, user_id)
);
create index on public.complaints (fundraiser_id) where not resolved;

-- ---------------------------------------------------------------------
-- Деньги: платежи ELQR и журнал поступлений
-- ---------------------------------------------------------------------
create table public.subscriptions (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null unique references public.profiles (id) on delete cascade default auth.uid(),
  amount           bigint not null check (amount > 0),
  day              smallint not null check (day between 1 and 28),
  fundraiser_id    uuid references public.fundraisers (id) on delete set null, -- null — фонду
  active           boolean not null default true,
  last_reminded_on date,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
create index on public.subscriptions (day) where active;

-- Аукцион добра.
create table public.auction_lots (
  id            uuid primary key default gen_random_uuid(),
  title         text not null,
  title_ky      text,
  owner_name    text not null,                           -- чья вещь (известный человек)
  owner_name_ky text,
  story         text not null default '',
  story_ky      text,
  cover_path    text,
  start_price   bigint not null check (start_price > 0),
  step          bigint not null check (step > 0),
  starts_at     timestamptz not null default now(),
  ends_at       timestamptz not null,
  fundraiser_id uuid references public.fundraisers (id) on delete set null, -- null — в фонд

  -- считает сервер
  status        public.lot_status not null default 'active',
  current_price bigint,                                  -- последняя ставка
  bids_count    int not null default 0,
  leader_id     uuid references public.profiles (id) on delete set null,
  closed_early  boolean not null default false,
  ended_at      timestamptz,
  winner_id     uuid references public.profiles (id) on delete set null,
  final_price   bigint,
  pay_deadline  timestamptz,
  paid_at       timestamptz,

  created_by    uuid references public.profiles (id) on delete set null default auth.uid(),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  check (ends_at > starts_at)
);
create index on public.auction_lots (status, ends_at);

create table public.bids (
  id         uuid primary key default gen_random_uuid(),
  lot_id     uuid not null references public.auction_lots (id) on delete cascade,
  user_id    uuid not null references public.profiles (id) on delete cascade,
  amount     bigint not null check (amount > 0),
  created_at timestamptz not null default now()
);
create index on public.bids (lot_id, amount desc);

-- Платёж ELQR. Создаёт сервер (RPC create_payment), подтверждает вебхук банка.
create table public.payments (
  id                  uuid primary key default gen_random_uuid(),
  user_id             uuid references public.profiles (id) on delete set null,
  purpose             public.payment_purpose not null,
  amount              bigint not null check (amount > 0),
  fundraiser_id       uuid references public.fundraisers (id) on delete set null,
  lot_id              uuid references public.auction_lots (id) on delete set null,
  subscription_id     uuid references public.subscriptions (id) on delete set null,
  anonymous           boolean not null default false,
  status              public.payment_status not null default 'created',
  provider            text not null default 'elqr',
  provider_payment_id text unique,
  qr_payload          text,                              -- строка для QR
  pay_url             text,                              -- ссылка банка (iOS — открыть в браузере)
  expires_at          timestamptz not null,
  paid_at             timestamptz,
  raw                 jsonb,                             -- последний ответ/вебхук банка
  created_at          timestamptz not null default now()
);
create index on public.payments (status, expires_at);
create index on public.payments (user_id, created_at desc);
create index on public.payments (fundraiser_id) where status = 'created';

-- Предложения вещей.
create table public.item_offers (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade default auth.uid(),
  kind          public.item_kind not null,
  description   text not null check (char_length(description) between 3 and 1000),
  condition     public.item_condition not null,
  delivery      public.item_delivery not null,
  address       text not null default '',                -- для самовывоза
  fundraiser_id uuid references public.fundraisers (id) on delete set null, -- null — кому нужнее
  state         public.offer_state not null default 'pending',
  value         bigint not null default 0 check (value >= 0), -- оценка админа, сом
  admin_note    text not null default '',
  reviewed_by   uuid references public.profiles (id) on delete set null,
  reviewed_at   timestamptz,
  delivered_at  timestamptz,
  created_at    timestamptz not null default now()
);
create index on public.item_offers (state, created_at);

-- Журнал поступлений («приход» в отчётах). Засчитанные (confirmed) строки
-- двигают счётчики сбора и пользователя.
create table public.donations (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid references public.profiles (id) on delete set null,
  donor_label   text not null default '',                -- имя на момент платежа («Аноним»)
  fundraiser_id uuid references public.fundraisers (id) on delete set null, -- null — общий фонд
  amount        bigint not null check (amount > 0),
  method        public.income_method not null,
  status        public.donation_status not null default 'pending',
  anonymous     boolean not null default false,
  payment_id    uuid unique references public.payments (id) on delete set null,
  item_offer_id uuid unique references public.item_offers (id) on delete set null,
  lot_id        uuid unique references public.auction_lots (id) on delete set null,
  bank_name     text not null default '',                -- для чека: Optima, MBank…
  paid_on       date,                                    -- для чека: дата перевода
  note          text not null default '',
  admin_note    text not null default '',
  reviewed_by   uuid references public.profiles (id) on delete set null,
  confirmed_at  timestamptz,
  created_at    timestamptz not null default now()
);
create index on public.donations (status, created_at);
create index on public.donations (confirmed_at) where status = 'confirmed';
create index on public.donations (user_id, confirmed_at) where status = 'confirmed';
create index on public.donations (fundraiser_id) where status = 'confirmed';

-- ---------------------------------------------------------------------
-- Волонтёры и помощь делом
-- ---------------------------------------------------------------------
create table public.service_offers (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade default auth.uid(),
  skill       public.skill not null,
  text        text not null check (char_length(text) between 3 and 1000),
  hours       int not null check (hours between 1 and 744), -- часов в месяц
  status      public.review_status not null default 'pending',
  admin_note  text not null default '',
  reviewed_by uuid references public.profiles (id) on delete set null,
  reviewed_at timestamptz,
  created_at  timestamptz not null default now()
);

-- «Я участвовал в проекте» → админ подтверждает → +1 проект волонтёру.
create table public.volunteer_claims (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.profiles (id) on delete cascade default auth.uid(),
  fundraiser_id uuid references public.fundraisers (id) on delete set null,
  project       text not null,                           -- «Тёплая зима»
  happened_on   date not null,
  note          text not null default '',
  status        public.review_status not null default 'pending',
  admin_note    text not null default '',
  reviewed_by   uuid references public.profiles (id) on delete set null,
  reviewed_at   timestamptz,
  created_at    timestamptz not null default now()
);
create index on public.volunteer_claims (status, created_at);
create index on public.volunteer_claims (user_id, happened_on) where status = 'approved';

-- ---------------------------------------------------------------------
-- Партнёры и лепёшки
-- ---------------------------------------------------------------------
create table public.partners (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  kind       text not null,                              -- кафе, аптека…
  kind_ky    text,
  offer      text not null,                              -- «Скидка 10%»
  offer_ky   text,
  cost       bigint not null check (cost > 0),           -- в лепёшках
  logo_path  text,
  address    text not null default '',
  active     boolean not null default true,
  position   int not null default 0,
  created_at timestamptz not null default now()
);

create table public.redemptions (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.profiles (id) on delete cascade,
  partner_id uuid not null references public.partners (id) on delete restrict,
  cost       bigint not null,
  code       text not null unique,                       -- показать кассиру
  used_at    timestamptz,
  created_at timestamptz not null default now()
);
create index on public.redemptions (user_id, created_at desc);

-- Пункты приёма вещей (для карты).
create table public.drop_points (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  city       text not null,
  address    text not null default '',
  hours      text not null default '',
  lat        double precision,
  lng        double precision,
  active     boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- Новости и уведомления
-- ---------------------------------------------------------------------
create table public.news (
  id           uuid primary key default gen_random_uuid(),
  title        text not null,
  title_ky     text,
  text         text not null,
  text_ky      text,
  cover_path   text,
  published_at timestamptz,                              -- null — черновик
  notified     boolean not null default false,           -- рассылка уже ушла
  created_by   uuid references public.profiles (id) on delete set null default auth.uid(),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index on public.news (published_at desc) where published_at is not null;

-- user_id = null — уведомление для всех (рассылка).
create table public.notifications (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid references public.profiles (id) on delete cascade,
  kind       public.notification_kind not null,
  title      text not null,
  title_ky   text,
  body       text not null default '',
  body_ky    text,
  data       jsonb not null default '{}',                -- {"fundraiser_id": ...} для перехода
  pushed_at  timestamptz,
  created_at timestamptz not null default now()
);
create index on public.notifications (user_id, created_at desc);
create index on public.notifications (created_at desc) where user_id is null;

create table public.notification_reads (
  notification_id uuid not null references public.notifications (id) on delete cascade,
  user_id         uuid not null references public.profiles (id) on delete cascade,
  read_at         timestamptz not null default now(),
  primary key (user_id, notification_id)
);

create table public.push_tokens (
  token      text primary key,
  user_id    uuid not null references public.profiles (id) on delete cascade default auth.uid(),
  platform   text not null check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now()
);
create index on public.push_tokens (user_id);

-- ---------------------------------------------------------------------
-- Вложения (фото, видео, документы) — ровно к одной записи
-- ---------------------------------------------------------------------
create table public.attachments (
  id                 uuid primary key default gen_random_uuid(),
  kind               public.attachment_kind not null,
  bucket             text not null check (bucket in ('public', 'private')),
  path               text not null,
  mime               text not null default '',
  size               bigint not null default 0,
  application_id     uuid references public.applications (id) on delete cascade,
  fundraiser_id      uuid references public.fundraisers (id) on delete cascade,
  report_id          uuid references public.fundraiser_reports (id) on delete cascade,
  expense_id         uuid references public.expenses (id) on delete cascade,
  donation_id        uuid references public.donations (id) on delete cascade,
  item_offer_id      uuid references public.item_offers (id) on delete cascade,
  volunteer_claim_id uuid references public.volunteer_claims (id) on delete cascade,
  lot_id             uuid references public.auction_lots (id) on delete cascade,
  news_id            uuid references public.news (id) on delete cascade,
  uploaded_by        uuid references public.profiles (id) on delete set null default auth.uid(),
  created_at         timestamptz not null default now(),
  unique (bucket, path),
  check (num_nonnulls(application_id, fundraiser_id, report_id, expense_id, donation_id,
                      item_offer_id, volunteer_claim_id, lot_id, news_id) = 1)
);
create index on public.attachments (application_id) where application_id is not null;
create index on public.attachments (fundraiser_id) where fundraiser_id is not null;
create index on public.attachments (report_id) where report_id is not null;
create index on public.attachments (expense_id) where expense_id is not null;
create index on public.attachments (donation_id) where donation_id is not null;
create index on public.attachments (item_offer_id) where item_offer_id is not null;

-- ---------------------------------------------------------------------
-- Журнал действий сотрудников
-- ---------------------------------------------------------------------
create table public.audit_log (
  id         bigint generated always as identity primary key,
  actor      uuid,
  action     text not null,                              -- insert/update/delete или имя RPC
  entity     text not null,                              -- таблица
  entity_id  text,
  diff       jsonb not null default '{}',
  created_at timestamptz not null default now()
);
create index on public.audit_log (created_at desc);
create index on public.audit_log (entity, entity_id);

-- ---------------------------------------------------------------------
-- Права: кто сейчас вызывает
-- ---------------------------------------------------------------------
create function private.staff_role() returns public.staff_role
language sql stable security definer set search_path = '' as $$
  select s.role from public.staff s
  join public.profiles p on p.id = s.user_id
  where s.user_id = auth.uid() and not p.blocked
$$;

create function private.is_staff() returns boolean
language sql stable as $$ select private.staff_role() is not null $$;

-- Может менять данные: владелец или «изменение».
create function private.can_edit() returns boolean
language sql stable as $$ select private.staff_role() in ('owner', 'editor') $$;

create function private.is_owner() returns boolean
language sql stable as $$ select private.staff_role() = 'owner' $$;

-- Вошёл и не заблокирован.
create function private.is_active_user() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and not blocked)
$$;

create function private.require_edit() returns void
language plpgsql stable as $$
begin
  if not private.can_edit() then
    raise exception 'forbidden: нужен доступ «изменение»' using errcode = '42501';
  end if;
end $$;

create function private.require_staff() returns void
language plpgsql stable as $$
begin
  if not private.is_staff() then
    raise exception 'forbidden: нужен доступ к кабинету' using errcode = '42501';
  end if;
end $$;

create function private.require_owner() returns void
language plpgsql stable as $$
begin
  if not private.is_owner() then
    raise exception 'forbidden: только владелец' using errcode = '42501';
  end if;
end $$;

create function private.require_user() returns uuid
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  b  boolean;
begin
  if me is null then
    raise exception 'auth_required: войдите по номеру телефона' using errcode = '28000';
  end if;
  select blocked into b from public.profiles where id = me;
  if b then
    raise exception 'blocked: аккаунт заблокирован' using errcode = '42501';
  end if;
  return me;
end $$;

-- Имя для показа другим: имя или псевдоним, если человек скрыл имя.
create function private.display_name(p public.profiles) returns text
language sql stable as $$
  select case
    when p.show_name and btrim(p.name) <> '' then p.name
    else coalesce(nullif(btrim(p.nickname), ''), 'Благотворитель')
  end
$$;
