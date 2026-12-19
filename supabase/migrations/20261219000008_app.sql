-- =====================================================================
-- Беш Ташта · 8/8 · Для приложения
-- =====================================================================
-- Публичные цифры для главной и «сейчас помогают» по всем сборам сразу
-- (чтобы список сборов не делал по запросу на каждую карточку).

-- Сколько у фонда благотворителей, волонтёров и нуждающихся.
create function public.public_stats() returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'donors',     (select count(*) from public.profiles where total_donated > 0 and not blocked),
    'volunteers', (select count(*) from public.profiles
                    where (is_volunteer or volunteer_projects > 0) and not blocked),
    'needy',      (select count(*) from public.fundraisers where status <> 'removed'),
    'active_fundraisers', (select count(*) from public.fundraisers where status = 'active')
  )
$$;

-- «Сейчас помогают»: открытые QR по каждому активному сбору.
create function public.helping_now_all() returns table (fundraiser_id uuid, n int)
language sql stable security definer set search_path = '' as $$
  select p.fundraiser_id, count(distinct coalesce(p.user_id::text, p.id::text))::int
    from public.payments p
    join public.fundraisers f on f.id = p.fundraiser_id and f.status = 'active'
   where p.status = 'created' and p.expires_at > now()
   group by p.fundraiser_id
$$;

revoke all on function public.public_stats(), public.helping_now_all() from public;
grant execute on function public.public_stats(), public.helping_now_all() to anon, authenticated, service_role;

-- Realtime: приложение слушает изменения сборов, лотов и ставок, чтобы
-- суммы и «вашу ставку перебили» обновлялись без перезагрузки. Строки
-- по-прежнему проходят RLS (ставки видны только свои — для ленты
-- приложение перечитывает bids_feed).
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table
      public.fundraisers, public.auction_lots, public.bids, public.notifications, public.payments;
  end if;
end $$;
