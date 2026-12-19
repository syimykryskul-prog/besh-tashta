-- =====================================================================
-- Беш Ташта · 7/7 · Фоновые задачи (pg_cron) и push (pg_net)
-- =====================================================================

-- Раз в минуту: завершить торги по времени, просроченные QR, отложенные
-- новости, неоплаченные лоты.
create function private.tick() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  r record;
  n public.news;
  lots int := 0; expired int := 0; news int := 0; unpaid int := 0;
begin
  for r in select id from public.auction_lots where status = 'active' and ends_at <= now() loop
    perform private.finish_lot(r.id, false);
    lots := lots + 1;
  end loop;

  -- 15 минут запаса: банк может прислать вебхук с опозданием
  -- (payment_succeeded всё равно примет оплату и по истёкшему QR).
  update public.payments set status = 'expired'
   where status = 'created' and expires_at < now() - interval '15 minutes';
  get diagnostics expired = row_count;

  for n in select * from public.news where published_at <= now() and not notified loop
    perform private.publish_news(n);
    news := news + 1;
  end loop;

  for r in update public.auction_lots set status = 'unpaid'
            where status = 'ended' and winner_id is not null and pay_deadline < now()
           returning id, title loop
    perform private.notify_staff('Лот не оплачен: ' || r.title,
      'Победитель не оплатил вовремя. Отмените лот или выставьте заново.',
      jsonb_build_object('lot_id', r.id));
    unpaid := unpaid + 1;
  end loop;

  return jsonb_build_object('lots', lots, 'expired', expired, 'news', news, 'unpaid', unpaid);
end $$;

-- Раз в день (09:00 по Бишкеку): напоминания о ежемесячной помощи.
create function private.daily() returns int
language plpgsql security definer set search_path = '' as $$
declare s public.subscriptions; n int := 0;
begin
  for s in select * from public.subscriptions
            where active and day = extract(day from now() at time zone private.tz())
              and last_reminded_on is distinct from private.today() loop
    perform private.remind_subscription(s);
    n := n + 1;
  end loop;
  return n;
end $$;

revoke all on function private.tick(), private.daily() from public, anon, authenticated;

do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    create extension if not exists pg_cron with schema pg_catalog;
    perform cron.schedule('bt-tick', '* * * * *', 'select private.tick()');
    perform cron.schedule('bt-daily', '0 3 * * *', 'select private.daily()'); -- 03:00 UTC = 09:00 Бишкек
  else
    raise notice 'pg_cron недоступен: запускайте private.tick() и private.daily() по расписанию сами';
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Push: каждое новое уведомление → Edge Function push-dispatch.
-- Адрес и секрет хранятся в Supabase Vault:
--   select vault.create_secret('https://<project>.supabase.co/functions/v1/push-dispatch', 'push_dispatch_url');
--   select vault.create_secret('<случайная строка = PUSH_DISPATCH_SECRET>', 'push_dispatch_secret');
-- Если секретов или pg_net нет — уведомление просто сохраняется (видно в
-- приложении), push не уходит.
-- ---------------------------------------------------------------------
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_net') then
    create extension if not exists pg_net;
  end if;
end $$;

create function private.push_notification() returns trigger
language plpgsql security definer set search_path = '' as $$
declare url text; secret text;
begin
  -- Нет Vault или pg_net (локальная разработка) — push не отправляем.
  if to_regclass('vault.decrypted_secrets') is null or to_regproc('net.http_post') is null then
    return new;
  end if;
  execute $q$select max(decrypted_secret) filter (where name = 'push_dispatch_url'),
                    max(decrypted_secret) filter (where name = 'push_dispatch_secret')
               from vault.decrypted_secrets
              where name in ('push_dispatch_url', 'push_dispatch_secret')$q$
     into url, secret;
  if url is null then return new; end if;
  execute $q$select net.http_post(url := $1, body := $2, headers := $3)$q$
    using url, jsonb_build_object('notification_id', new.id),
          jsonb_build_object('Content-Type', 'application/json', 'x-push-secret', coalesce(secret, ''));
  return new;
exception when others then
  -- Push не должен ломать основное действие (оплату, ставку…).
  raise warning 'push-dispatch: %', sqlerrm;
  return new;
end $$;

create trigger notifications_push after insert on public.notifications
  for each row execute function private.push_notification();
