-- =====================================================================
-- Беш Ташта · 3/7 · Логика: триггеры и функции для приложения
-- =====================================================================
-- Ошибки RPC: текст начинается с машинного кода, затем двоеточие и
-- пояснение по-русски, например «too_low: минимальная ставка 50 000 сом».
-- Приложение показывает свой перевод по коду (до двоеточия).
--   auth_required, blocked, forbidden, not_found, invalid, too_low,
--   ended, fundraiser_closed, not_enough_nan, already_paid, conflict

-- ---------------------------------------------------------------------
-- Новый пользователь: профиль создаётся сам при первом входе по SMS
-- ---------------------------------------------------------------------
create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, phone, lang)
  values (
    new.id,
    nullif(public.phone_digits(new.phone), ''),
    case when new.raw_user_meta_data->>'lang' = 'ky' then 'ky'::public.app_lang else 'ru' end
  )
  on conflict (id) do nothing;
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

create function private.handle_user_phone() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.profiles set phone = nullif(public.phone_digits(new.phone), '')
  where id = new.id;
  return new;
end $$;

create trigger on_auth_user_phone
  after update of phone on auth.users
  for each row when (old.phone is distinct from new.phone)
  execute function private.handle_user_phone();

create trigger profiles_touch before update on public.profiles
  for each row execute function private.touch();
create trigger staff_touch before update on public.staff
  for each row execute function private.touch();
create trigger applications_touch before update on public.applications
  for each row execute function private.touch();
create trigger fundraisers_touch before update on public.fundraisers
  for each row execute function private.touch();
create trigger subscriptions_touch before update on public.subscriptions
  for each row execute function private.touch();
create trigger lots_touch before update on public.auction_lots
  for each row execute function private.touch();
create trigger news_touch before update on public.news
  for each row execute function private.touch();

-- ---------------------------------------------------------------------
-- Уведомления
-- ---------------------------------------------------------------------
-- p_user = null — всем. Push отправляет Edge Function push-dispatch
-- (вызывается триггером из 7/7).
create function private.notify(
  p_user uuid, p_kind public.notification_kind,
  p_title text, p_title_ky text, p_body text, p_body_ky text,
  p_data jsonb default '{}'
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare id uuid;
begin
  insert into public.notifications (user_id, kind, title, title_ky, body, body_ky, data)
  values (p_user, p_kind, p_title, p_title_ky, coalesce(p_body, ''), p_body_ky, coalesce(p_data, '{}'))
  returning notifications.id into id;
  return id;
end $$;

-- Всем сотрудникам с правом «изменение» и владельцам.
create function private.notify_staff(
  p_title text, p_body text, p_data jsonb default '{}'
) returns void
language sql security definer set search_path = '' as $$
  insert into public.notifications (user_id, kind, title, body, data)
  select s.user_id, 'system', p_title, p_body, p_data
  from public.staff s where s.role in ('owner', 'editor')
$$;

-- ---------------------------------------------------------------------
-- Сторожа: клиент не может подделать счётчики и статусы
-- ---------------------------------------------------------------------
create function private.guard_fundraiser() returns trigger
language plpgsql as $$
begin
  if private.is_trusted() then return new; end if;
  if tg_op = 'INSERT' then
    new.collected := 0; new.donors_count := 0; new.paid_out := 0;
    new.complaints_count := 0; new.under_review := false;
    new.status := 'active'; new.close_reason := null; new.closed_at := null; new.closed_by := null;
    new.removed_reason := null; new.removed_at := null; new.removed_by := null; new.moved_to_fund := 0;
    new.created_by := auth.uid();
    return new;
  end if;
  if (new.collected, new.donors_count, new.paid_out, new.complaints_count, new.under_review,
      new.status, new.close_reason, new.closed_at, new.closed_by, new.removed_reason,
      new.removed_at, new.removed_by, new.moved_to_fund, new.created_by, new.created_at)
     is distinct from
     (old.collected, old.donors_count, old.paid_out, old.complaints_count, old.under_review,
      old.status, old.close_reason, old.closed_at, old.closed_by, old.removed_reason,
      old.removed_at, old.removed_by, old.moved_to_fund, old.created_by, old.created_at) then
    raise exception 'forbidden: счётчики и статус сбора меняются только через функции сервера'
      using errcode = '42501';
  end if;
  if old.status = 'removed' then
    raise exception 'forbidden: удалённый сбор нельзя менять' using errcode = '42501';
  end if;
  return new;
end $$;

create trigger fundraisers_guard before insert or update on public.fundraisers
  for each row execute function private.guard_fundraiser();

create function private.guard_lot() returns trigger
language plpgsql as $$
begin
  if private.is_trusted() then return new; end if;
  if tg_op = 'INSERT' then
    new.status := 'active'; new.current_price := null; new.bids_count := 0; new.leader_id := null;
    new.closed_early := false; new.ended_at := null; new.winner_id := null; new.final_price := null;
    new.pay_deadline := null; new.paid_at := null; new.created_by := auth.uid();
    return new;
  end if;
  if (new.status, new.current_price, new.bids_count, new.leader_id, new.closed_early, new.ended_at,
      new.winner_id, new.final_price, new.pay_deadline, new.paid_at, new.created_by)
     is distinct from
     (old.status, old.current_price, old.bids_count, old.leader_id, old.closed_early, old.ended_at,
      old.winner_id, old.final_price, old.pay_deadline, old.paid_at, old.created_by) then
    raise exception 'forbidden: торги меняются только через функции сервера' using errcode = '42501';
  end if;
  if old.bids_count > 0 and (new.start_price, new.step) is distinct from (old.start_price, old.step) then
    raise exception 'conflict: после первой ставки цену и шаг менять нельзя';
  end if;
  if old.status <> 'active' then
    raise exception 'conflict: торги уже завершены';
  end if;
  return new;
end $$;

create trigger lots_guard before insert or update on public.auction_lots
  for each row execute function private.guard_lot();

-- Заявки, предложения, жалобы, чеки: клиент создаёт только «на проверке»
-- и не может сам себя одобрить.
create function private.guard_submission() returns trigger
language plpgsql as $$
declare j jsonb;
begin
  if private.is_trusted() then return new; end if;
  j := to_jsonb(new);
  if tg_op = 'INSERT' then
    if j ? 'user_id' then j := j || jsonb_build_object('user_id', auth.uid()); end if;
    if j ? 'submitted_by' then j := j || jsonb_build_object('submitted_by', auth.uid()); end if;
    if j ? 'status' then j := j || '{"status": "pending"}'; end if;
    if j ? 'state' then j := j || '{"state": "pending"}'; end if;
    if j ? 'resolved' then j := j || '{"resolved": false, "resolved_by": null, "resolved_at": null}'; end if;
    if j ? 'reviewed_by' then j := j || '{"reviewed_by": null, "reviewed_at": null, "admin_note": ""}'; end if;
    if j ? 'value' then j := j || '{"value": 0}'; end if;
    if j ? 'delivered_at' then j := j || '{"delivered_at": null}'; end if;
    if j ? 'fundraiser_id' and tg_table_name = 'applications' then j := j || '{"fundraiser_id": null}'; end if;
    new := jsonb_populate_record(new, j);
    return new;
  end if;

  -- UPDATE от клиента: разрешено только автору, пока «на проверке» или
  -- «дослать документы»; после правки снова «на проверке».
  if j->>'status' not in ('pending', 'need_info') or (to_jsonb(old)->>'status') not in ('pending', 'need_info') then
    raise exception 'conflict: заявка уже рассмотрена';
  end if;
  j := j || jsonb_build_object(
    'status', 'pending',
    'reviewed_by', to_jsonb(old)->'reviewed_by',
    'reviewed_at', to_jsonb(old)->'reviewed_at',
    'admin_note', to_jsonb(old)->'admin_note',
    'user_id', to_jsonb(old)->'user_id');
  if j ? 'fundraiser_id' and tg_table_name = 'applications' then
    j := j || jsonb_build_object('fundraiser_id', to_jsonb(old)->'fundraiser_id');
  end if;
  new := jsonb_populate_record(new, j);
  return new;
end $$;

create trigger applications_guard before insert or update on public.applications
  for each row execute function private.guard_submission();
create trigger item_offers_guard before insert on public.item_offers
  for each row execute function private.guard_submission();
create trigger service_offers_guard before insert on public.service_offers
  for each row execute function private.guard_submission();
create trigger volunteer_claims_guard before insert on public.volunteer_claims
  for each row execute function private.guard_submission();
create trigger payout_details_guard before insert on public.payout_details
  for each row execute function private.guard_submission();
create trigger complaints_guard before insert on public.complaints
  for each row execute function private.guard_submission();

create function private.guard_comment() returns trigger
language plpgsql as $$
begin
  if private.is_trusted() then return new; end if;
  new.user_id := auth.uid();
  new.deleted_at := null;
  new.deleted_by := null;
  new.text := btrim(new.text);
  return new;
end $$;

create trigger comments_guard before insert on public.comments
  for each row execute function private.guard_comment();

-- ---------------------------------------------------------------------
-- Поступления (donations): засчитанная сумма двигает сбор и профиль
-- ---------------------------------------------------------------------
-- Важно: НЕ security definer — иначе is_trusted() внутри всегда true.
create function private.donation_before() returns trigger
language plpgsql set search_path = '' as $$
declare
  p public.profiles;
  trusted boolean := private.is_trusted();
begin
  if tg_op = 'INSERT' then
    if not trusted then
      -- Клиент может добавить только чек о переводе — на проверку.
      if new.method <> 'receipt' then
        raise exception 'forbidden: сам клиент добавляет только чек перевода' using errcode = '42501';
      end if;
      new.user_id := auth.uid();
      new.status := 'pending';
      new.payment_id := null; new.item_offer_id := null; new.lot_id := null;
      new.admin_note := ''; new.reviewed_by := null; new.confirmed_at := null;
    end if;
    if new.user_id is not null then
      select * into p from public.profiles where id = new.user_id;
      new.donor_label := case
        when new.anonymous then 'Аноним'
        else coalesce(nullif(new.donor_label, ''), private.display_name(p)) end;
    elsif coalesce(new.donor_label, '') = '' then
      new.donor_label := case when new.anonymous then 'Аноним' else 'Гость' end;
    end if;
  else
    if not trusted then
      raise exception 'forbidden: поступления меняются только через функции сервера' using errcode = '42501';
    end if;
    if old.status = 'confirmed' and
       (new.amount, new.user_id, new.fundraiser_id, new.method) is distinct from
       (old.amount, old.user_id, old.fundraiser_id, old.method) then
      raise exception 'conflict: засчитанное поступление нельзя изменить — отмените его и добавьте новое';
    end if;
  end if;
  if new.status = 'confirmed' and new.confirmed_at is null then
    new.confirmed_at := now();
  end if;
  return new;
end $$;

create trigger donations_before before insert or update on public.donations
  for each row execute function private.donation_before();

-- Сбор собран: закрыть и поблагодарить всех, кто помог.
create function private.on_goal_reached(f public.fundraisers) returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.fundraisers
     set status = 'closed', close_reason = 'goal_reached', closed_at = now()
   where id = f.id and status = 'active';

  insert into public.notifications (user_id, kind, title, title_ky, body, body_ky, data)
  select distinct d.user_id, 'fundraiser'::public.notification_kind,
         'Сбор закрыт: ' || f.title, 'Чогултуу жабылды: ' || coalesce(f.title_ky, f.title),
         'Вся сумма собрана. Спасибо, что помогли! Отчёт фонда появится в карточке сбора.',
         'Бардык сумма чогулду. Жардам бергениңизге рахмат! Фонддун отчёту чогултуунун баракчасында чыгат.',
         jsonb_build_object('fundraiser_id', f.id)
    from public.donations d
   where d.fundraiser_id = f.id and d.status = 'confirmed' and d.user_id is not null;

  if f.beneficiary_id is not null then
    perform private.notify(f.beneficiary_id, 'fundraiser',
      'Ваш сбор собран!', 'Сиздин чогултууңуз толук чогулду!',
      'Собрано ' || private.som(f.collected) || '. Фонд свяжется с вами насчёт выплаты.',
      private.som(f.collected) || ' чогулду. Фонд төлөм боюнча сиз менен байланышат.',
      jsonb_build_object('fundraiser_id', f.id));
  end if;
end $$;

create function private.donation_after() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  was   bigint := 0;
  now_  bigint := 0;
  delta bigint;
  f     public.fundraisers;
  title text := 'общий фонд';
  title_ky text := 'жалпы фонд';
  nan   bigint;
begin
  if tg_op = 'UPDATE' and old.status = 'confirmed' then was := old.amount; end if;
  if new.status = 'confirmed' then now_ := new.amount; end if;
  delta := now_ - was;
  if delta = 0 then return new; end if;

  if new.fundraiser_id is not null then
    update public.fundraisers
       set collected = greatest(collected + delta, 0),
           donors_count = greatest(donors_count + sign(delta)::int, 0)
     where id = new.fundraiser_id
    returning * into f;
    if found then
      title := f.title; title_ky := coalesce(f.title_ky, f.title);
      if f.status = 'active' and f.collected >= f.goal then
        perform private.on_goal_reached(f);
      end if;
    end if;
  end if;

  if new.user_id is not null then
    update public.profiles
       set total_donated = greatest(total_donated + delta, 0),
           last_amount = case when delta > 0 and new.method in ('elqr', 'monthly') then new.amount else last_amount end
     where id = new.user_id;

    if delta > 0 then
      nan := public.nan_for(new.amount);
      if new.method = 'items' then
        perform private.notify(new.user_id, 'thanks',
          'Рахмат! Вещь принята', 'Рахмат! Буюм кабыл алынды',
          'Фонд принял вашу вещь. Оценка ' || private.som(new.amount) || ' засчитана в рейтинг, +'
            || nan || ' ' || private.lepeshka_word(nan) || '.',
          'Фонд буюмуңузду кабыл алды. ' || private.som(new.amount) || ' баасы рейтингге кошулду, +' || nan || ' нан.',
          jsonb_build_object('donation_id', new.id, 'fundraiser_id', new.fundraiser_id));
      elsif new.method = 'auction' then
        perform private.notify(new.user_id, 'auction',
          'Рахмат! Лот оплачен', 'Рахмат! Лот төлөндү',
          private.som(new.amount) || ' пойдут на благотворительность: ' || title || '. +' || nan || ' ' || private.lepeshka_word(nan) || '.',
          private.som(new.amount) || ' кайрымдуулукка кетет: ' || title_ky || '. +' || nan || ' нан.',
          jsonb_build_object('donation_id', new.id, 'lot_id', new.lot_id));
      else
        perform private.notify(new.user_id, 'thanks',
          'Рахмат!', 'Рахмат!',
          'Ваша помощь ' || private.som(new.amount) || ' для «' || title || '» засчитана. +'
            || nan || ' ' || private.lepeshka_word(nan) || '.',
          'Сиздин ' || private.som(new.amount) || ' жардамыңыз «' || title_ky || '» үчүн эсептелди. +' || nan || ' нан.',
          jsonb_build_object('donation_id', new.id, 'fundraiser_id', new.fundraiser_id));
      end if;
    end if;
  end if;
  return new;
end $$;

create trigger donations_after after insert or update on public.donations
  for each row execute function private.donation_after();

-- ---------------------------------------------------------------------
-- Расходы: выплаты по сбору считаются в fundraisers.paid_out
-- ---------------------------------------------------------------------
create function private.expense_after() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op in ('UPDATE', 'DELETE') and old.kind = 'payout' and old.fundraiser_id is not null then
    update public.fundraisers set paid_out = greatest(paid_out - old.amount, 0) where id = old.fundraiser_id;
  end if;
  if tg_op in ('INSERT', 'UPDATE') and new.kind = 'payout' and new.fundraiser_id is not null then
    update public.fundraisers set paid_out = paid_out + new.amount where id = new.fundraiser_id;
  end if;
  return coalesce(new, old);
end $$;

create trigger expenses_after after insert or update or delete on public.expenses
  for each row execute function private.expense_after();

-- ---------------------------------------------------------------------
-- Жалобы: >100 — на проверку, >1000 — удалить сбор, деньги в фонд
-- ---------------------------------------------------------------------
create function private.remove_fundraiser(p_id uuid, p_reason public.remove_reason, p_by uuid)
returns public.fundraisers
language plpgsql security definer set search_path = '' as $$
declare f public.fundraisers;
begin
  update public.fundraisers
     set status = 'removed', removed_reason = p_reason, removed_at = now(), removed_by = p_by,
         moved_to_fund = greatest(collected - paid_out, 0), under_review = false
   where id = p_id and status <> 'removed'
  returning * into f;
  if not found then
    raise exception 'not_found: сбор не найден или уже удалён';
  end if;

  update public.complaints set resolved = true, resolved_at = now(), resolved_by = p_by
   where fundraiser_id = p_id and not resolved;
  -- Неоплаченные QR больше не нужны; подписки и лоты — в общий фонд.
  update public.payments set status = 'cancelled' where fundraiser_id = p_id and status = 'created';
  update public.subscriptions set fundraiser_id = null where fundraiser_id = p_id;
  update public.auction_lots set fundraiser_id = null where fundraiser_id = p_id;

  if f.beneficiary_id is not null then
    perform private.notify(f.beneficiary_id, 'application',
      'Сбор снят с публикации', 'Чогултуу жарыяланбай калды',
      case when p_reason = 'complaints'
        then 'Сбор удалён автоматически из-за большого числа жалоб. Собранные деньги переданы в фонд.'
        else 'Сбор удалён администратором фонда. Собранные деньги переданы в фонд.' end,
      case when p_reason = 'complaints'
        then 'Даттануулар көп болгондуктан чогултуу автоматтык түрдө өчүрүлдү. Чогулган акча фондго өттү.'
        else 'Чогултууну фонддун администратору өчүрдү. Чогулган акча фондго өттү.' end,
      jsonb_build_object('fundraiser_id', f.id));
  end if;
  return f;
end $$;

create function private.complaint_after() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  f public.fundraisers;
  review_at bigint := private.setting_int('complaints_review_threshold');
  remove_at bigint := private.setting_int('complaints_remove_threshold');
  was_review boolean;
begin
  select under_review into was_review from public.fundraisers where id = new.fundraiser_id;
  update public.fundraisers
     set complaints_count = complaints_count + 1,
         under_review = under_review or complaints_count + 1 > review_at
   where id = new.fundraiser_id
  returning * into f;

  if f.complaints_count > remove_at and f.status <> 'removed' then
    perform private.remove_fundraiser(f.id, 'complaints', null);
    perform private.notify_staff('Сбор удалён по жалобам: ' || f.title,
      'Больше ' || remove_at || ' жалоб. Собранные деньги переданы в общий фонд.',
      jsonb_build_object('fundraiser_id', f.id));
  elsif f.under_review and not was_review then
    perform private.notify_staff('Сбор на проверке: ' || f.title,
      'Больше ' || review_at || ' жалоб. Проверьте сбор в разделе «Жалобы».',
      jsonb_build_object('fundraiser_id', f.id));
  end if;
  return new;
end $$;

create trigger complaints_after after insert on public.complaints
  for each row execute function private.complaint_after();

-- ---------------------------------------------------------------------
-- Волонтёры: подтверждённое участие = +1 проект
-- ---------------------------------------------------------------------
create function private.volunteer_claim_after() returns trigger
language plpgsql security definer set search_path = '' as $$
declare d int := 0;
begin
  if new.status = 'approved' and old.status <> 'approved' then d := 1; end if;
  if old.status = 'approved' and new.status <> 'approved' then d := -1; end if;
  if d <> 0 then
    update public.profiles
       set volunteer_projects = greatest(volunteer_projects + d, 0),
           is_volunteer = true
     where id = new.user_id;
  end if;
  return new;
end $$;

create trigger volunteer_claims_after after update of status on public.volunteer_claims
  for each row execute function private.volunteer_claim_after();

-- ---------------------------------------------------------------------
-- Рассылки: новый сбор и опубликованная новость — всем
-- ---------------------------------------------------------------------
create function private.fundraiser_published() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform private.notify(null, 'fundraiser',
    'Новый сбор: ' || new.title, 'Жаңы чогултуу: ' || coalesce(new.title_ky, new.title),
    left(new.story, 200), left(coalesce(new.story_ky, new.story), 200),
    jsonb_build_object('fundraiser_id', new.id));
  return new;
end $$;

create trigger fundraisers_published after insert on public.fundraisers
  for each row when (new.status = 'active')
  execute function private.fundraiser_published();

create function private.publish_news(n public.news) returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.news set notified = true where id = n.id and not notified;
  if found then
    perform private.notify(null, 'news', n.title, coalesce(n.title_ky, n.title),
      left(n.text, 200), left(coalesce(n.text_ky, n.text), 200),
      jsonb_build_object('news_id', n.id));
  end if;
end $$;

create function private.news_after() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.published_at is not null and new.published_at <= now() and not new.notified then
    perform private.publish_news(new);
  end if;
  return new;
end $$;

create trigger news_after after insert or update of published_at on public.news
  for each row execute function private.news_after();

-- =====================================================================
-- RPC для приложения
-- =====================================================================

-- Кто я: профиль, статусы, лепёшки, права в кабинете, непрочитанные.
create function public.me() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  p public.profiles;
  s public.subscriptions;
begin
  select * into p from public.profiles where id = auth.uid();
  if not found then return null; end if;
  select * into s from public.subscriptions where user_id = p.id;
  return to_jsonb(p) || jsonb_build_object(
    'display_name',     private.display_name(p),
    'donor_status',     public.donor_status(p.total_donated),
    'volunteer_status', public.volunteer_status(p.volunteer_projects),
    'nan_balance',      public.nan_for(p.total_donated) - p.nan_spent,
    'staff_role',       (select role from public.staff where user_id = p.id),
    'unread',           public.unread_count(),
    'subscription',     case when s.id is null then null else to_jsonb(s) end
  );
end $$;

-- Непрочитанные уведомления (личные + рассылки с момента регистрации,
-- и за 30 дней до неё — чтобы новичок видел свежие новости).
create function public.unread_count() returns int
language sql stable security definer set search_path = '' as $$
  select count(*)::int
    from public.notifications n
    join public.profiles p on p.id = auth.uid()
   where (n.user_id = p.id or (n.user_id is null and n.created_at > p.created_at - interval '30 days'))
     and not exists (select 1 from public.notification_reads r
                      where r.notification_id = n.id and r.user_id = p.id)
$$;

-- Отметить прочитанными: список id или (null) все.
create function public.mark_notifications_read(p_ids uuid[] default null) returns int
language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); n int;
begin
  if me is null then raise exception 'auth_required: войдите' using errcode = '28000'; end if;
  insert into public.notification_reads (notification_id, user_id)
  select id, me from public.notifications
   where (user_id = me or user_id is null)
     and (p_ids is null or id = any (p_ids))
  on conflict do nothing;
  get diagnostics n = row_count;
  return n;
end $$;

-- «Сейчас помогают N человек»: открытые (неоплаченные и не истёкшие) QR.
create function public.helping_now(p_fundraiser uuid) returns int
language sql stable security definer set search_path = '' as $$
  select count(distinct coalesce(user_id::text, id::text))::int
    from public.payments
   where fundraiser_id = p_fundraiser and status = 'created' and expires_at > now()
$$;

-- Рейтинг.
--   p_kind:    donors | volunteers
--   p_period:  month | all
--   p_segment: all | male | female | company
-- Анонимные пожертвования считаются в статус и лепёшки, но не в публичный
-- рейтинг. Заблокированные в рейтинг не попадают.
create function public.rating(
  p_kind text default 'donors', p_period text default 'all',
  p_segment text default 'all', p_limit int default 100
) returns table (
  place bigint, user_id uuid, name text, avatar_path text,
  gender public.gender, value bigint, status public.member_status, is_me boolean
)
language plpgsql stable security definer set search_path = '' as $$
declare since timestamptz := case when p_period = 'month' then private.month_start() else '-infinity'::timestamptz end;
begin
  if p_kind not in ('donors', 'volunteers') or p_period not in ('month', 'all')
     or p_segment not in ('all', 'male', 'female', 'company') then
    raise exception 'invalid: неизвестный разрез рейтинга';
  end if;

  return query
  with v as (
    select d.user_id as uid, sum(d.amount)::bigint as val
      from public.donations d
     where p_kind = 'donors' and d.status = 'confirmed' and not d.anonymous
       and d.user_id is not null and d.confirmed_at >= since
     group by d.user_id
    union all
    select c.user_id, count(*)::bigint
      from public.volunteer_claims c
     where p_kind = 'volunteers' and p_period = 'month' and c.status = 'approved'
       and c.happened_on >= (since at time zone private.tz())::date
     group by c.user_id
    union all
    select p.id, p.volunteer_projects::bigint
      from public.profiles p
     where p_kind = 'volunteers' and p_period = 'all' and p.volunteer_projects > 0
  )
  select rank() over (order by v.val desc),
         p.id, private.display_name(p), p.avatar_path, p.gender, v.val,
         case when p_kind = 'donors' then public.donor_status(p.total_donated)
              else public.volunteer_status(p.volunteer_projects) end,
         p.id = auth.uid()
    from v join public.profiles p on p.id = v.uid
   where not p.blocked and v.val > 0
     and (p_segment = 'all' or p.gender::text = p_segment)
   order by v.val desc, p.created_at
   limit least(greatest(p_limit, 1), 500);
end $$;

-- Создать платёж ELQR. Вызывает Edge Function elqr-create от имени
-- пользователя, затем сама дописывает QR от банка (service_role).
create function public.create_payment(
  p_purpose public.payment_purpose,
  p_amount bigint default null,
  p_fundraiser uuid default null,
  p_lot uuid default null,
  p_anonymous boolean default false
) returns public.payments
language plpgsql security definer set search_path = '' as $$
declare
  me  uuid := private.require_user();
  f   public.fundraisers;
  l   public.auction_lots;
  s   public.subscriptions;
  pay public.payments;
  amt bigint := p_amount;
  fid uuid := p_fundraiser;
  sid uuid;
begin
  if p_purpose = 'donation' then
    if fid is not null then
      select * into f from public.fundraisers where id = fid;
      if not found or f.status = 'removed' then raise exception 'not_found: сбор не найден'; end if;
      if f.status <> 'active' then raise exception 'fundraiser_closed: сбор уже закрыт'; end if;
    end if;
  elsif p_purpose = 'monthly' then
    select * into s from public.subscriptions where user_id = me and active;
    if not found then raise exception 'not_found: ежемесячная помощь не включена'; end if;
    amt := coalesce(amt, s.amount);
    fid := s.fundraiser_id;
    sid := s.id;
    if fid is not null and not exists (select 1 from public.fundraisers where id = fid and status = 'active') then
      fid := null; -- сбор закрыт — помощь идёт в фонд
    end if;
  elsif p_purpose = 'auction' then
    select * into l from public.auction_lots where id = p_lot;
    if not found then raise exception 'not_found: лот не найден'; end if;
    if l.status = 'paid' then raise exception 'already_paid: лот уже оплачен'; end if;
    if l.status not in ('ended', 'unpaid') or l.winner_id is distinct from me then
      raise exception 'forbidden: оплатить лот может только победитель после торгов' using errcode = '42501';
    end if;
    amt := l.final_price;
    fid := l.fundraiser_id;
  end if;

  if amt is null or amt < private.setting_int('min_donation') or amt > private.setting_int('max_donation') then
    raise exception 'invalid: сумма от % до % сом', private.setting_int('min_donation'), private.setting_int('max_donation');
  end if;

  insert into public.payments (user_id, purpose, amount, fundraiser_id, lot_id, subscription_id, anonymous, expires_at)
  values (me, p_purpose, amt, fid, case when p_purpose = 'auction' then p_lot end, sid, coalesce(p_anonymous, false),
          now() + make_interval(mins => private.setting_int('payment_ttl_minutes')::int))
  returning * into pay;
  return pay;
end $$;

-- Банк подтвердил оплату (вебхук ELQR, только service_role). Повторный
-- вызов ничего не делает. Возвращает id поступления.
create function public.payment_succeeded(
  p_payment uuid, p_provider_id text, p_amount bigint, p_raw jsonb default '{}'
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  pay public.payments;
  d   uuid;
  fid uuid;
begin
  select * into pay from public.payments where id = p_payment for update;
  if not found then raise exception 'not_found: платёж не найден'; end if;
  if pay.status = 'paid' then
    select id into d from public.donations where payment_id = pay.id;
    return d;
  end if;
  if p_amount <> pay.amount then
    update public.payments set status = 'failed', raw = p_raw where id = pay.id;
    raise exception 'invalid: сумма оплаты % не совпадает с платежом %', p_amount, pay.amount;
  end if;

  update public.payments
     set status = 'paid', paid_at = now(), raw = p_raw,
         provider_payment_id = coalesce(p_provider_id, provider_payment_id)
   where id = pay.id;

  -- Деньги удалённого сбора идут в общий фонд.
  fid := pay.fundraiser_id;
  if fid is not null and exists (select 1 from public.fundraisers where id = fid and status = 'removed') then
    fid := null;
  end if;

  insert into public.donations (user_id, fundraiser_id, amount, method, status, anonymous, payment_id, lot_id)
  values (pay.user_id, fid, pay.amount,
          case pay.purpose when 'auction' then 'auction'::public.income_method
                           when 'monthly' then 'monthly' else 'elqr' end,
          'confirmed', pay.anonymous, pay.id, pay.lot_id)
  returning id into d;

  if pay.purpose = 'auction' then
    update public.auction_lots set status = 'paid', paid_at = now() where id = pay.lot_id;
  end if;
  return d;
end $$;

create function public.payment_failed(p_payment uuid, p_status public.payment_status, p_raw jsonb default '{}')
returns void
language sql security definer set search_path = '' as $$
  update public.payments set status = p_status, raw = p_raw
   where id = p_payment and status = 'created' and p_status in ('failed', 'expired', 'cancelled')
$$;

-- Ставка на аукционе.
create function public.place_bid(p_lot uuid, p_amount bigint) returns public.auction_lots
language plpgsql security definer set search_path = '' as $$
declare
  me   uuid := private.require_user();
  l    public.auction_lots;
  prev uuid;
  min_next bigint;
  snipe int := private.setting_int('auction_antisnipe_minutes')::int;
begin
  select * into l from public.auction_lots where id = p_lot for update;
  if not found then raise exception 'not_found: лот не найден'; end if;
  if l.status <> 'active' or now() >= l.ends_at then raise exception 'ended: торги завершены'; end if;
  if now() < l.starts_at then raise exception 'ended: торги ещё не начались'; end if;

  min_next := case when l.bids_count = 0 then l.start_price else l.current_price + l.step end;
  if p_amount is null or p_amount < min_next then
    raise exception 'too_low: минимальная ставка %', private.som(min_next);
  end if;

  prev := l.leader_id;
  insert into public.bids (lot_id, user_id, amount) values (l.id, me, p_amount);
  update public.auction_lots
     set current_price = p_amount, bids_count = bids_count + 1, leader_id = me,
         ends_at = case when snipe > 0 and ends_at - now() < make_interval(mins => snipe)
                        then now() + make_interval(mins => snipe) else ends_at end
   where id = l.id
  returning * into l;

  if prev is not null and prev <> me then
    perform private.notify(prev, 'auction',
      'Вашу ставку перебили', 'Сиздин коюмуңуздан ашып кетишти',
      '«' || l.title || '»: новая ставка ' || private.som(p_amount) || '.',
      '«' || coalesce(l.title_ky, l.title) || '»: жаңы коюм ' || private.som(p_amount) || '.',
      jsonb_build_object('lot_id', l.id));
  end if;
  return l;
end $$;

-- Обменять лепёшки на скидку партнёра. Возвращает код для кассира.
create function public.redeem(p_partner uuid) returns public.redemptions
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := private.require_user();
  p  public.profiles;
  pr public.partners;
  r  public.redemptions;
begin
  select * into pr from public.partners where id = p_partner and active;
  if not found then raise exception 'not_found: партнёр не найден'; end if;
  select * into p from public.profiles where id = me for update;
  if public.nan_for(p.total_donated) - p.nan_spent < pr.cost then
    raise exception 'not_enough_nan: не хватает лепёшек';
  end if;
  update public.profiles set nan_spent = nan_spent + pr.cost where id = me;
  insert into public.redemptions (user_id, partner_id, cost, code)
  values (me, pr.id, pr.cost, upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8)))
  returning * into r;
  return r;
end $$;

-- Удалить комментарий: автор или сотрудник с правом «изменение».
create function public.delete_comment(p_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare c public.comments;
begin
  select * into c from public.comments where id = p_id and deleted_at is null;
  if not found then raise exception 'not_found: комментарий не найден'; end if;
  if c.user_id is distinct from auth.uid() and not private.can_edit() then
    raise exception 'forbidden: удалить может автор или администратор' using errcode = '42501';
  end if;
  update public.comments set deleted_at = now(), deleted_by = auth.uid() where id = p_id;
end $$;

-- Ежемесячная помощь: включить/изменить (день 1–28) или выключить.
create function public.set_subscription(p_amount bigint, p_day int, p_fundraiser uuid default null)
returns public.subscriptions
language plpgsql security definer set search_path = '' as $$
declare me uuid := private.require_user(); s public.subscriptions;
begin
  if p_amount is null or p_amount < private.setting_int('min_donation') then
    raise exception 'invalid: сумма слишком мала';
  end if;
  if p_day not between 1 and 28 then raise exception 'invalid: день от 1 до 28'; end if;
  insert into public.subscriptions (user_id, amount, day, fundraiser_id, active)
  values (me, p_amount, p_day, p_fundraiser, true)
  on conflict (user_id) do update
     set amount = excluded.amount, day = excluded.day, fundraiser_id = excluded.fundraiser_id,
         active = true,
         last_reminded_on = case when public.subscriptions.day = excluded.day
                                 then public.subscriptions.last_reminded_on end
  returning * into s;
  -- Если сегодня и есть выбранный день — напомнить сразу (как в прототипе).
  perform private.remind_subscription(s);
  return s;
end $$;

create function public.cancel_subscription() returns void
language sql security definer set search_path = '' as $$
  update public.subscriptions set active = false where user_id = auth.uid()
$$;

create function private.remind_subscription(s public.subscriptions) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not s.active or extract(day from now() at time zone private.tz()) <> s.day
     or s.last_reminded_on = private.today() then
    return;
  end if;
  update public.subscriptions set last_reminded_on = private.today() where id = s.id;
  perform private.notify(s.user_id, 'reminder',
    'Сегодня день вашей ежемесячной помощи', 'Бүгүн ай сайынкы жардамыңыздын күнү',
    'Пожертвуйте ' || private.som(s.amount) || ' фонду «Беш Ташта». Спасибо, что вы с нами!',
    '«Беш Ташта» фондуна ' || private.som(s.amount) || ' жардам бериңиз. Биз менен болгонуңузга рахмат!',
    jsonb_build_object('subscription_id', s.id, 'amount', s.amount, 'action', 'pay_monthly'));
end $$;

-- ---------------------------------------------------------------------
-- Публичные представления (без телефонов и служебных полей)
-- ---------------------------------------------------------------------
create view public.public_profiles with (security_invoker = false) as
  select p.id, private.display_name(p) as name, p.avatar_path, p.about, p.city, p.gender,
         public.donor_status(p.total_donated) as donor_status,
         public.volunteer_status(p.volunteer_projects) as volunteer_status,
         p.is_donor, p.is_volunteer, p.created_at
    from public.profiles p
   where not p.blocked;

create view public.comments_feed with (security_invoker = false) as
  select c.id, c.fundraiser_id, c.user_id, private.display_name(p) as author,
         p.avatar_path, c.text, c.created_at, c.user_id = auth.uid() as mine
    from public.comments c
    join public.profiles p on p.id = c.user_id
    join public.fundraisers f on f.id = c.fundraiser_id
   where c.deleted_at is null and f.status <> 'removed';

create view public.bids_feed with (security_invoker = false) as
  select b.id, b.lot_id, private.display_name(p) as bidder, b.amount, b.created_at,
         b.user_id = auth.uid() as mine
    from public.bids b join public.profiles p on p.id = b.user_id;
