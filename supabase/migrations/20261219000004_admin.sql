-- =====================================================================
-- Беш Ташта · 4/7 · Кабинет администратора: RPC, отчёты, журнал
-- =====================================================================
-- Права:
--   owner  — всё, плюс сотрудники, настройки, отмена засчитанных денег;
--   editor — проверка, сборы, новости, расходы, модерация, аукцион;
--   viewer — только просмотр (читает всё, ничего не меняет).

-- ---------------------------------------------------------------------
-- Журнал действий сотрудников
-- ---------------------------------------------------------------------
create function private.log(p_action text, p_entity text, p_id text, p_diff jsonb default '{}')
returns void
language sql security definer set search_path = '' as $$
  insert into public.audit_log (actor, action, entity, entity_id, diff)
  values (auth.uid(), p_action, p_entity, p_id, coalesce(p_diff, '{}'))
$$;

-- Прямые изменения таблиц сотрудниками (формы админки) — с разницей
-- «было/стало». Действия клиентов и автоматика не пишутся.
create function private.audit_row() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  o jsonb := case when tg_op <> 'INSERT' then to_jsonb(old) end;
  n jsonb := case when tg_op <> 'DELETE' then to_jsonb(new) end;
  d jsonb;
begin
  if auth.uid() is null or not exists (select 1 from public.staff where user_id = auth.uid()) then
    return coalesce(new, old);
  end if;
  if tg_op = 'UPDATE' then
    select coalesce(jsonb_object_agg(k, jsonb_build_object('old', o->k, 'new', n->k)), '{}')
      into d
      from jsonb_object_keys(n) k
     where (o->k) is distinct from (n->k) and k not in ('updated_at');
    if d = '{}' then return new; end if;
  else
    d := coalesce(n, o);
  end if;
  insert into public.audit_log (actor, action, entity, entity_id, diff)
  values (auth.uid(), lower(tg_op), tg_table_name,
          coalesce(n->>'id', o->>'id', n->>'key', o->>'key', n->>'user_id', o->>'user_id'), d);
  return coalesce(new, old);
end $$;

do $$
declare t text;
begin
  foreach t in array array['staff', 'settings', 'fundraisers', 'budget_lines', 'fundraiser_needs',
    'fundraiser_reports', 'expenses', 'donations', 'auction_lots', 'news', 'partners', 'drop_points',
    'payout_details', 'applications', 'item_offers', 'service_offers', 'volunteer_claims']
  loop
    execute format('create trigger %I after insert or update or delete on public.%I
                    for each row execute function private.audit_row()', t || '_audit', t);
  end loop;
end $$;

-- «1 год», «3 года», «41 год», «7 лет»
create function private.years_word(n int) returns text
language sql immutable as $$
  select case
    when n % 10 = 1 and n % 100 <> 11 then 'год'
    when n % 10 between 2 and 4 and (n % 100 < 12 or n % 100 > 14) then 'года'
    else 'лет'
  end
$$;

-- ---------------------------------------------------------------------
-- Очередь проверки
-- ---------------------------------------------------------------------
create function public.admin_queue_counts() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
begin
  perform private.require_staff();
  return jsonb_build_object(
    'applications', (select count(*) from public.applications where status = 'pending'),
    'payout_details', (select count(*) from public.payout_details where status = 'pending'),
    'receipts', (select count(*) from public.donations where status = 'pending' and method = 'receipt'),
    'volunteers', (select count(*) from public.volunteer_claims where status = 'pending'),
    'items', (select count(*) from public.item_offers where state = 'pending'),
    'services', (select count(*) from public.service_offers where status = 'pending'),
    'complaints', (select count(*) from public.fundraisers where under_review and status <> 'removed'),
    'unpaid_lots', (select count(*) from public.auction_lots where status = 'unpaid')
  );
end $$;

-- Заявка нуждающегося: одобрить (создаётся сбор), отклонить или
-- попросить дослать документы. p_fund может переопределить поля сбора:
-- {"title": "...", "title_ky": "...", "goal": 300000, "urgent": true,
--  "story": "...", "story_ky": "...", "city": "...", "category": "treatment"}
create function public.review_application(
  p_id uuid, p_decision public.review_status, p_note text default '', p_fund jsonb default '{}'
) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  a public.applications;
  f public.fundraisers;
  j jsonb := coalesce(p_fund, '{}');
begin
  perform private.require_edit();
  select * into a from public.applications where id = p_id for update;
  if not found then raise exception 'not_found: заявка не найдена'; end if;
  if a.status in ('approved', 'rejected') then raise exception 'conflict: заявка уже рассмотрена'; end if;
  if p_decision = 'pending' then raise exception 'invalid: решение — approved, rejected или need_info'; end if;
  if p_decision in ('rejected', 'need_info') and btrim(coalesce(p_note, '')) = '' then
    raise exception 'invalid: напишите причину / что дослать';
  end if;

  update public.applications
     set status = p_decision, admin_note = coalesce(p_note, ''), reviewed_by = auth.uid(), reviewed_at = now()
   where id = a.id;

  if p_decision = 'approved' then
    insert into public.fundraisers (title, title_ky, city, category, story, story_ky, goal, urgent,
                                    beneficiary_id, application_id, created_by)
    values (
      coalesce(j->>'title', a.full_name || case when a.age is not null then ', ' || a.age || ' ' || private.years_word(a.age) else '' end),
      j->>'title_ky',
      coalesce(j->>'city', a.city),
      coalesce((j->>'category')::public.fund_category, a.category),
      coalesce(j->>'story', a.story),
      j->>'story_ky',
      coalesce((j->>'goal')::bigint, a.goal),
      coalesce((j->>'urgent')::boolean, false),
      a.user_id, a.id, auth.uid())
    returning * into f;
    update public.applications set fundraiser_id = f.id where id = a.id;
    update public.profiles set is_needy = true where id = a.user_id;
    -- Фото заявки (не документы) можно показать в сборе — админ выбирает
    -- обложку в карточке сбора; документы остаются приватными.
    perform private.notify(a.user_id, 'application',
      'Заявка одобрена', 'Арызыңыз жактырылды',
      'Сбор «' || f.title || '» опубликован. Пришлите реквизиты для выплаты в приложении.',
      '«' || coalesce(f.title_ky, f.title) || '» чогултуусу жарыяланды. Төлөм үчүн реквизиттерди тиркемеде жөнөтүңүз.',
      jsonb_build_object('fundraiser_id', f.id, 'application_id', a.id));
  elsif p_decision = 'need_info' then
    perform private.notify(a.user_id, 'application',
      'Нужно дослать документы', 'Документтерди кошумча жөнөтүү керек',
      p_note, p_note, jsonb_build_object('application_id', a.id));
  else
    perform private.notify(a.user_id, 'application',
      'Заявка отклонена', 'Арызыңыз четке кагылды',
      p_note, p_note, jsonb_build_object('application_id', a.id));
  end if;

  perform private.log('review_application', 'applications', a.id::text,
    jsonb_build_object('decision', p_decision, 'note', p_note, 'fundraiser_id', f.id));
  return jsonb_build_object('application_id', a.id, 'status', p_decision, 'fundraiser_id', f.id);
end $$;

-- Реквизиты для выплаты.
create function public.review_payout_details(p_id uuid, p_decision public.review_status, p_note text default '')
returns void
language plpgsql security definer set search_path = '' as $$
declare d public.payout_details; f public.fundraisers;
begin
  perform private.require_edit();
  select * into d from public.payout_details where id = p_id for update;
  if not found then raise exception 'not_found: реквизиты не найдены'; end if;
  if d.status <> 'pending' then raise exception 'conflict: реквизиты уже проверены'; end if;
  if p_decision not in ('approved', 'rejected') then raise exception 'invalid: approved или rejected'; end if;

  if p_decision = 'approved' then
    -- Прежние действующие реквизиты сбора заменяются новыми.
    update public.payout_details
       set status = 'rejected', admin_note = 'Заменены новыми реквизитами', reviewed_by = auth.uid(), reviewed_at = now()
     where fundraiser_id = d.fundraiser_id and status = 'approved';
  end if;
  update public.payout_details
     set status = p_decision, admin_note = coalesce(p_note, ''), reviewed_by = auth.uid(), reviewed_at = now()
   where id = d.id;

  select * into f from public.fundraisers where id = d.fundraiser_id;
  if d.submitted_by is not null then
    perform private.notify(d.submitted_by, 'application',
      case when p_decision = 'approved' then 'Реквизиты подтверждены' else 'Реквизиты не приняты' end,
      case when p_decision = 'approved' then 'Реквизиттер тастыкталды' else 'Реквизиттер кабыл алынган жок' end,
      coalesce(nullif(p_note, ''), f.title), coalesce(nullif(p_note, ''), coalesce(f.title_ky, f.title)),
      jsonb_build_object('fundraiser_id', d.fundraiser_id));
  end if;
  perform private.log('review_payout_details', 'payout_details', d.id::text,
    jsonb_build_object('decision', p_decision, 'note', p_note));
end $$;

-- Чек перевода: засчитать (можно поправить сумму по чеку) или отклонить.
create function public.review_receipt(
  p_id uuid, p_decision public.donation_status, p_note text default '', p_amount bigint default null
) returns public.donations
language plpgsql security definer set search_path = '' as $$
declare d public.donations;
begin
  perform private.require_edit();
  select * into d from public.donations where id = p_id for update;
  if not found or d.method <> 'receipt' then raise exception 'not_found: чек не найден'; end if;
  if d.status <> 'pending' then raise exception 'conflict: чек уже проверен'; end if;
  if p_decision = 'pending' then raise exception 'invalid: confirmed или rejected'; end if;

  if p_amount is not null and p_amount <> d.amount then
    if p_amount <= 0 then raise exception 'invalid: сумма должна быть больше нуля'; end if;
    update public.donations set amount = p_amount where id = d.id;
  end if;
  update public.donations
     set status = p_decision, admin_note = coalesce(p_note, ''), reviewed_by = auth.uid()
   where id = d.id
  returning * into d;

  if p_decision = 'rejected' and d.user_id is not null then
    perform private.notify(d.user_id, 'thanks', 'Чек не засчитан', 'Чек эсептелген жок',
      coalesce(nullif(p_note, ''), 'Проверьте сумму и получателя перевода.'),
      coalesce(nullif(p_note, ''), 'Которуунун суммасын жана алуучусун текшериңиз.'),
      jsonb_build_object('donation_id', d.id));
  end if;
  perform private.log('review_receipt', 'donations', d.id::text,
    jsonb_build_object('decision', p_decision, 'amount', d.amount, 'note', p_note));
  return d;
end $$;

-- Отменить засчитанное поступление (ошибка, возврат). Только владелец.
create function public.cancel_donation(p_id uuid, p_note text) returns void
language plpgsql security definer set search_path = '' as $$
declare d public.donations;
begin
  perform private.require_owner();
  if btrim(coalesce(p_note, '')) = '' then raise exception 'invalid: укажите причину отмены'; end if;
  select * into d from public.donations where id = p_id for update;
  if not found then raise exception 'not_found: поступление не найдено'; end if;
  if d.status <> 'confirmed' then raise exception 'conflict: поступление не засчитано'; end if;
  update public.donations set status = 'rejected', admin_note = p_note, reviewed_by = auth.uid() where id = d.id;
  perform private.log('cancel_donation', 'donations', d.id::text, jsonb_build_object('amount', d.amount, 'note', p_note));
end $$;

-- Поступление вручную: наличные в фонде или перевод, который пришёл
-- без чека в приложении. Сразу засчитывается.
create function public.admin_add_income(
  p_amount bigint, p_fundraiser uuid default null, p_method public.income_method default 'cash',
  p_user uuid default null, p_label text default '', p_note text default '',
  p_anonymous boolean default false
) returns public.donations
language plpgsql security definer set search_path = '' as $$
declare d public.donations;
begin
  perform private.require_edit();
  if p_method not in ('cash', 'receipt') then raise exception 'invalid: вручную — только cash или receipt'; end if;
  if p_amount is null or p_amount <= 0 then raise exception 'invalid: сумма должна быть больше нуля'; end if;
  if p_fundraiser is not null and not exists (select 1 from public.fundraisers where id = p_fundraiser and status <> 'removed') then
    raise exception 'not_found: сбор не найден';
  end if;
  insert into public.donations (user_id, donor_label, fundraiser_id, amount, method, status, anonymous, note, reviewed_by)
  values (p_user, coalesce(p_label, ''), p_fundraiser, p_amount, p_method, 'confirmed', p_anonymous, coalesce(p_note, ''), auth.uid())
  returning * into d;
  perform private.log('admin_add_income', 'donations', d.id::text, jsonb_build_object('amount', p_amount, 'method', p_method));
  return d;
end $$;

-- Подтвердить участие волонтёра (+1 проект) или отклонить.
create function public.review_volunteer_claim(p_id uuid, p_decision public.review_status, p_note text default '')
returns void
language plpgsql security definer set search_path = '' as $$
declare c public.volunteer_claims;
begin
  perform private.require_edit();
  select * into c from public.volunteer_claims where id = p_id for update;
  if not found then raise exception 'not_found: запись не найдена'; end if;
  if c.status <> 'pending' then raise exception 'conflict: уже проверено'; end if;
  if p_decision not in ('approved', 'rejected') then raise exception 'invalid: approved или rejected'; end if;
  update public.volunteer_claims
     set status = p_decision, admin_note = coalesce(p_note, ''), reviewed_by = auth.uid(), reviewed_at = now()
   where id = c.id;
  perform private.notify(c.user_id, 'thanks',
    case when p_decision = 'approved' then 'Рахмат! Участие подтверждено' else 'Участие не подтверждено' end,
    case when p_decision = 'approved' then 'Рахмат! Катышууңуз тастыкталды' else 'Катышууңуз тастыкталган жок' end,
    case when p_decision = 'approved' then '«' || c.project || '» засчитан в ваш рейтинг волонтёра.' else coalesce(p_note, '') end,
    case when p_decision = 'approved' then '«' || c.project || '» ыктыярчы рейтингиңизге кошулду.' else coalesce(p_note, '') end,
    jsonb_build_object('volunteer_claim_id', c.id));
end $$;

create function public.review_service_offer(p_id uuid, p_decision public.review_status, p_note text default '')
returns void
language plpgsql security definer set search_path = '' as $$
declare s public.service_offers;
begin
  perform private.require_edit();
  select * into s from public.service_offers where id = p_id for update;
  if not found then raise exception 'not_found: предложение не найдено'; end if;
  if p_decision not in ('approved', 'rejected') then raise exception 'invalid: approved или rejected'; end if;
  update public.service_offers
     set status = p_decision, admin_note = coalesce(p_note, ''), reviewed_by = auth.uid(), reviewed_at = now()
   where id = s.id;
  if p_decision = 'approved' then
    update public.profiles set is_volunteer = true where id = s.user_id;
  end if;
  perform private.notify(s.user_id, 'thanks',
    case when p_decision = 'approved' then 'Рахмат! Фонд свяжется с вами' else 'Предложение помощи' end,
    case when p_decision = 'approved' then 'Рахмат! Фонд сиз менен байланышат' else 'Жардам сунушу' end,
    coalesce(nullif(p_note, ''), 'Спасибо, что готовы помочь делом.'),
    coalesce(nullif(p_note, ''), 'Иш менен жардам берүүгө даяр болгонуңузга рахмат.'),
    jsonb_build_object('service_offer_id', s.id));
end $$;

-- Вещи: принять и оценить (оценка идёт в рейтинг и лепёшки), отметить
-- «получено», отклонить (если уже была засчитана — оценка отменяется).
create function public.accept_item(p_id uuid, p_value bigint, p_note text default '') returns void
language plpgsql security definer set search_path = '' as $$
declare o public.item_offers;
begin
  perform private.require_edit();
  select * into o from public.item_offers where id = p_id for update;
  if not found then raise exception 'not_found: вещь не найдена'; end if;
  if o.state <> 'pending' then raise exception 'conflict: вещь уже рассмотрена'; end if;
  if p_value is null or p_value < 0 then raise exception 'invalid: оценка не может быть отрицательной'; end if;
  update public.item_offers
     set state = 'accepted', value = p_value, admin_note = coalesce(p_note, ''), reviewed_by = auth.uid(), reviewed_at = now()
   where id = o.id;
  if p_value > 0 then
    insert into public.donations (user_id, fundraiser_id, amount, method, status, item_offer_id, note, reviewed_by)
    values (o.user_id, o.fundraiser_id, p_value, 'items', 'confirmed', o.id, o.description, auth.uid());
  else
    perform private.notify(o.user_id, 'thanks', 'Рахмат! Вещь принята', 'Рахмат! Буюм кабыл алынды',
      'Фонд принял: ' || o.description, 'Фонд кабыл алды: ' || o.description,
      jsonb_build_object('item_offer_id', o.id));
  end if;
end $$;

create function public.deliver_item(p_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform private.require_edit();
  update public.item_offers set state = 'delivered', delivered_at = now()
   where id = p_id and state = 'accepted';
  if not found then raise exception 'conflict: сначала примите вещь'; end if;
end $$;

create function public.reject_item(p_id uuid, p_note text default '') returns void
language plpgsql security definer set search_path = '' as $$
declare o public.item_offers;
begin
  perform private.require_edit();
  select * into o from public.item_offers where id = p_id for update;
  if not found then raise exception 'not_found: вещь не найдена'; end if;
  if o.state = 'rejected' then return; end if;
  update public.item_offers
     set state = 'rejected', admin_note = coalesce(p_note, ''), reviewed_by = auth.uid(), reviewed_at = now()
   where id = o.id;
  update public.donations set status = 'rejected', admin_note = 'Вещь отклонена: ' || coalesce(p_note, '')
   where item_offer_id = o.id and status = 'confirmed';
  perform private.notify(o.user_id, 'thanks', 'Вещь не принята', 'Буюм кабыл алынган жок',
    coalesce(nullif(p_note, ''), o.description), coalesce(nullif(p_note, ''), o.description),
    jsonb_build_object('item_offer_id', o.id));
end $$;

-- ---------------------------------------------------------------------
-- Сборы
-- ---------------------------------------------------------------------
create function public.close_fundraiser(p_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform private.require_edit();
  update public.fundraisers
     set status = 'closed', close_reason = 'admin', closed_at = now(), closed_by = auth.uid()
   where id = p_id and status = 'active';
  if not found then raise exception 'conflict: сбор не активен'; end if;
  update public.payments set status = 'cancelled' where fundraiser_id = p_id and status = 'created';
  perform private.log('close_fundraiser', 'fundraisers', p_id::text);
end $$;

-- Вернуть закрытый вручную сбор (если сумма ещё не собрана).
create function public.reopen_fundraiser(p_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform private.require_edit();
  update public.fundraisers
     set status = 'active', close_reason = null, closed_at = null, closed_by = null
   where id = p_id and status = 'closed' and collected < goal;
  if not found then raise exception 'conflict: открыть можно только закрытый и не собранный сбор'; end if;
  perform private.log('reopen_fundraiser', 'fundraisers', p_id::text);
end $$;

-- Цель изменилась (смета выросла) — новая цель; если сбор был закрыт
-- по сумме, а теперь не добран, он снова открывается.
create function public.set_fundraiser_goal(p_id uuid, p_goal bigint) returns void
language plpgsql security definer set search_path = '' as $$
declare f public.fundraisers;
begin
  perform private.require_edit();
  if p_goal is null or p_goal <= 0 then raise exception 'invalid: цель должна быть больше нуля'; end if;
  update public.fundraisers set goal = p_goal where id = p_id and status <> 'removed' returning * into f;
  if not found then raise exception 'not_found: сбор не найден'; end if;
  if f.status = 'closed' and f.close_reason = 'goal_reached' and f.collected < f.goal then
    update public.fundraisers set status = 'active', close_reason = null, closed_at = null where id = p_id;
  elsif f.status = 'active' and f.collected >= f.goal then
    perform private.on_goal_reached(f);
  end if;
  perform private.log('set_fundraiser_goal', 'fundraisers', p_id::text, jsonb_build_object('goal', p_goal));
end $$;

create function public.admin_remove_fundraiser(p_id uuid, p_note text) returns public.fundraisers
language plpgsql security definer set search_path = '' as $$
declare f public.fundraisers;
begin
  perform private.require_edit();
  if btrim(coalesce(p_note, '')) = '' then raise exception 'invalid: укажите причину удаления'; end if;
  f := private.remove_fundraiser(p_id, 'admin', auth.uid());
  perform private.log('remove_fundraiser', 'fundraisers', p_id::text,
    jsonb_build_object('note', p_note, 'moved_to_fund', f.moved_to_fund));
  return f;
end $$;

-- Проверили по жалобам — всё в порядке: счётчик жалоб обнуляется.
create function public.clear_complaints(p_id uuid, p_note text default '') returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform private.require_edit();
  update public.fundraisers set complaints_count = 0, under_review = false where id = p_id and status <> 'removed';
  if not found then raise exception 'not_found: сбор не найден'; end if;
  update public.complaints set resolved = true, resolved_at = now(), resolved_by = auth.uid()
   where fundraiser_id = p_id and not resolved;
  perform private.log('clear_complaints', 'fundraisers', p_id::text, jsonb_build_object('note', p_note));
end $$;

-- Отчёт по сбору. Если p_expense_kind задан — сумма сразу записывается
-- расходом (обычно «выплата»), и отчёт ссылается на этот расход.
create function public.add_fundraiser_report(
  p_fundraiser uuid, p_text text, p_amount bigint default 0,
  p_text_ky text default null, p_expense_kind public.expense_kind default 'payout'
) returns public.fundraiser_reports
language plpgsql security definer set search_path = '' as $$
declare
  f public.fundraisers;
  e uuid;
  r public.fundraiser_reports;
begin
  perform private.require_edit();
  select * into f from public.fundraisers where id = p_fundraiser and status <> 'removed';
  if not found then raise exception 'not_found: сбор не найден'; end if;
  if btrim(coalesce(p_text, '')) = '' then raise exception 'invalid: опишите, на что потрачено'; end if;
  if coalesce(p_amount, 0) > 0 and p_expense_kind is not null then
    insert into public.expenses (kind, amount, note, fundraiser_id, created_by)
    values (p_expense_kind, p_amount, p_text, f.id, auth.uid())
    returning id into e;
  end if;
  insert into public.fundraiser_reports (fundraiser_id, text, text_ky, amount, expense_id, created_by)
  values (f.id, p_text, p_text_ky, coalesce(p_amount, 0), e, auth.uid())
  returning * into r;

  -- Тем, кто помог этому сбору — «фонд отчитался».
  insert into public.notifications (user_id, kind, title, title_ky, body, body_ky, data)
  select distinct d.user_id, 'fundraiser'::public.notification_kind,
         'Отчёт по сбору: ' || f.title, 'Чогултуу боюнча отчёт: ' || coalesce(f.title_ky, f.title),
         p_text, coalesce(p_text_ky, p_text),
         jsonb_build_object('fundraiser_id', f.id, 'report_id', r.id)
    from public.donations d
   where d.fundraiser_id = f.id and d.status = 'confirmed' and d.user_id is not null;
  return r;
end $$;

-- ---------------------------------------------------------------------
-- Модерация: 2 предупреждения, следующее — блокировка (можно и сразу)
-- ---------------------------------------------------------------------
create function private.check_moderatable(p_user uuid) returns public.profiles
language plpgsql security definer set search_path = '' as $$
declare p public.profiles;
begin
  perform private.require_edit();
  select * into p from public.profiles where id = p_user for update;
  if not found then raise exception 'not_found: пользователь не найден'; end if;
  if p.id = auth.uid() then raise exception 'forbidden: нельзя модерировать себя' using errcode = '42501'; end if;
  if exists (select 1 from public.staff where user_id = p.id and role = 'owner') then
    raise exception 'forbidden: владельца фонда модерировать нельзя' using errcode = '42501';
  end if;
  if exists (select 1 from public.staff where user_id = p.id) and not private.is_owner() then
    raise exception 'forbidden: сотрудника модерирует только владелец' using errcode = '42501';
  end if;
  return p;
end $$;

create function public.warn_user(p_user uuid, p_reason text default '') returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  p public.profiles := private.check_moderatable(p_user);
  maxw int := private.setting_int('max_warnings')::int;
  reason text := coalesce(nullif(btrim(p_reason), ''), 'Пожалуйста, соблюдайте правила');
  n int;
begin
  if p.blocked then raise exception 'conflict: пользователь уже заблокирован'; end if;
  if p.warnings >= maxw then
    -- Предупреждений уже максимум — это нарушение ведёт к блокировке.
    perform public.block_user(p_user, reason);
    return jsonb_build_object('warnings', p.warnings, 'blocked', true);
  end if;
  n := p.warnings + 1;
  update public.profiles set warnings = n where id = p.id;
  insert into public.moderation_events (user_id, action, reason, warnings_after, by_user)
  values (p.id, 'warn', reason, n, auth.uid());
  perform private.notify(p.id, 'moderation',
    'Предупреждение от фонда (' || n || ' из ' || maxw || ')', 'Фонддон эскертүү (' || n || '/' || maxw || ')',
    reason || '. После ' || maxw || ' предупреждений аккаунт блокируется.',
    reason || '. ' || maxw || ' эскертүүдөн кийин аккаунт бөгөттөлөт.');
  return jsonb_build_object('warnings', n, 'blocked', false);
end $$;

create function public.block_user(p_user uuid, p_reason text default '') returns void
language plpgsql security definer set search_path = '' as $$
declare p public.profiles := private.check_moderatable(p_user);
begin
  if p.blocked then return; end if;
  update public.profiles
     set blocked = true, blocked_at = now(), blocked_reason = coalesce(p_reason, '')
   where id = p.id;
  -- Заблокированный теряет доступ к кабинету и активные ставки не снимаются,
  -- но новые действия (ставки, комментарии, жалобы, заявки) запрещены.
  delete from public.staff where user_id = p.id;
  update public.payments set status = 'cancelled' where user_id = p.id and status = 'created';
  insert into public.moderation_events (user_id, action, reason, warnings_after, by_user)
  values (p.id, 'block', coalesce(p_reason, ''), p.warnings, auth.uid());
  perform private.notify(p.id, 'moderation', 'Аккаунт заблокирован', 'Аккаунт бөгөттөлдү',
    coalesce(nullif(p_reason, ''), 'Нарушение правил фонда.'),
    coalesce(nullif(p_reason, ''), 'Фонддун эрежелерин бузуу.'));
end $$;

-- Разблокировать и обнулить предупреждения.
create function public.unblock_user(p_user uuid, p_reason text default '') returns void
language plpgsql security definer set search_path = '' as $$
declare p public.profiles := private.check_moderatable(p_user);
begin
  update public.profiles
     set blocked = false, blocked_at = null, blocked_reason = null, warnings = 0
   where id = p.id;
  insert into public.moderation_events (user_id, action, reason, warnings_after, by_user)
  values (p.id, 'unblock', coalesce(p_reason, ''), 0, auth.uid());
  perform private.notify(p.id, 'moderation', 'Аккаунт разблокирован', 'Аккаунт бөгөттөн чыгарылды',
    'Предупреждения сброшены. Добро пожаловать обратно!', 'Эскертүүлөр жоюлду. Кайра кош келиңиз!');
end $$;

-- ---------------------------------------------------------------------
-- Сотрудники (только владелец)
-- ---------------------------------------------------------------------
-- Найти пользователя по номеру (любой формат: +996 700 000 001).
create function public.find_user_by_phone(p_phone text) returns table (
  id uuid, phone text, name text, city text, blocked boolean, staff_role public.staff_role
)
language plpgsql stable security definer set search_path = '' as $$
declare d text := public.phone_digits(p_phone);
begin
  perform private.require_staff();
  if length(d) = 9 then d := '996' || d; end if;
  return query
    select p.id, p.phone, p.name, p.city, p.blocked, s.role
      from public.profiles p left join public.staff s on s.user_id = p.id
     where p.phone = d;
end $$;

create function private.owners_left(p_except uuid) returns int
language sql stable security definer set search_path = '' as $$
  select count(*)::int from public.staff where role = 'owner' and user_id <> p_except
$$;

create function public.set_staff(p_user uuid, p_role public.staff_role) returns void
language plpgsql security definer set search_path = '' as $$
declare old_role public.staff_role;
begin
  perform private.require_owner();
  if exists (select 1 from public.profiles where id = p_user and blocked) then
    raise exception 'conflict: пользователь заблокирован';
  end if;
  if not exists (select 1 from public.profiles where id = p_user) then
    raise exception 'not_found: пользователь не найден — пусть сначала войдёт в приложение';
  end if;
  select role into old_role from public.staff where user_id = p_user;
  if old_role = 'owner' and p_role <> 'owner' and private.owners_left(p_user) = 0 then
    raise exception 'conflict: должен остаться хотя бы один владелец';
  end if;
  insert into public.staff (user_id, role, added_by) values (p_user, p_role, auth.uid())
  on conflict (user_id) do update set role = excluded.role;
  perform private.notify(p_user, 'system', 'Доступ к кабинету фонда', 'Фонддун кабинетине кирүү',
    'Вам выдан доступ: ' || case p_role when 'owner' then 'владелец' when 'editor' then 'изменение' else 'только просмотр' end || '.',
    'Сизге кирүү берилди: ' || case p_role when 'owner' then 'ээси' when 'editor' then 'өзгөртүү' else 'көрүү гана' end || '.');
end $$;

create function public.remove_staff(p_user uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare r public.staff_role;
begin
  perform private.require_owner();
  select role into r from public.staff where user_id = p_user;
  if not found then return; end if;
  if r = 'owner' and private.owners_left(p_user) = 0 then
    raise exception 'conflict: должен остаться хотя бы один владелец';
  end if;
  delete from public.staff where user_id = p_user;
end $$;

-- ---------------------------------------------------------------------
-- Аукцион
-- ---------------------------------------------------------------------
create function private.finish_lot(p_id uuid, p_early boolean) returns public.auction_lots
language plpgsql security definer set search_path = '' as $$
declare l public.auction_lots;
begin
  select * into l from public.auction_lots where id = p_id for update;
  if not found or l.status <> 'active' then return l; end if;
  update public.auction_lots
     set status = 'ended', closed_early = p_early, ended_at = now(),
         winner_id = leader_id, final_price = current_price,
         pay_deadline = case when leader_id is not null
                             then now() + make_interval(hours => private.setting_int('auction_pay_hours')::int) end
   where id = l.id
  returning * into l;
  if l.winner_id is not null then
    perform private.notify(l.winner_id, 'auction', 'Вы выиграли аукцион!', 'Сиз аукциондо уттуңуз!',
      '«' || l.title || '» — ваш за ' || private.som(l.final_price) || '. Оплатите через ELQR, и деньги пойдут на благотворительность.',
      '«' || coalesce(l.title_ky, l.title) || '» — ' || private.som(l.final_price) || 'го сиздики. ELQR аркылуу төлөңүз, акча кайрымдуулукка кетет.',
      jsonb_build_object('lot_id', l.id, 'action', 'pay_lot'));
  end if;
  return l;
end $$;

create function public.finish_lot(p_id uuid) returns public.auction_lots
language plpgsql security definer set search_path = '' as $$
declare l public.auction_lots;
begin
  perform private.require_edit();
  l := private.finish_lot(p_id, true);
  perform private.log('finish_lot', 'auction_lots', p_id::text);
  return l;
end $$;

create function public.cancel_lot(p_id uuid, p_note text) returns void
language plpgsql security definer set search_path = '' as $$
declare l public.auction_lots;
begin
  perform private.require_edit();
  select * into l from public.auction_lots where id = p_id for update;
  if not found then raise exception 'not_found: лот не найден'; end if;
  if l.status = 'paid' then raise exception 'conflict: лот уже оплачен'; end if;
  update public.auction_lots set status = 'cancelled', ended_at = coalesce(ended_at, now()) where id = l.id;
  update public.payments set status = 'cancelled' where lot_id = l.id and status = 'created';
  if coalesce(l.winner_id, l.leader_id) is not null then
    perform private.notify(coalesce(l.winner_id, l.leader_id), 'auction', 'Торги отменены', 'Тоорук жокко чыгарылды',
      '«' || l.title || '»: ' || coalesce(p_note, ''), '«' || coalesce(l.title_ky, l.title) || '»: ' || coalesce(p_note, ''),
      jsonb_build_object('lot_id', l.id));
  end if;
  perform private.log('cancel_lot', 'auction_lots', p_id::text, jsonb_build_object('note', p_note));
end $$;

-- ---------------------------------------------------------------------
-- Рассылка и настройки
-- ---------------------------------------------------------------------
create function public.broadcast(
  p_title text, p_body text, p_title_ky text default null, p_body_ky text default null,
  p_user uuid default null, p_data jsonb default '{}'
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare id uuid;
begin
  perform private.require_edit();
  if btrim(coalesce(p_title, '')) = '' then raise exception 'invalid: нужен заголовок'; end if;
  id := private.notify(p_user, 'system', p_title, p_title_ky, p_body, p_body_ky, p_data);
  perform private.log('broadcast', 'notifications', id::text, jsonb_build_object('title', p_title, 'user', p_user));
  return id;
end $$;

create function public.update_setting(p_key text, p_value jsonb) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform private.require_owner();
  if p_key in ('complaints_review_threshold', 'complaints_remove_threshold', 'max_warnings', 'som_per_nan',
               'min_donation', 'max_donation', 'payment_ttl_minutes', 'auction_pay_hours', 'auction_antisnipe_minutes')
     and (jsonb_typeof(p_value) <> 'number' or (p_value #>> '{}')::numeric < 0) then
    raise exception 'invalid: нужно неотрицательное число';
  end if;
  update public.settings set value = p_value, updated_at = now(), updated_by = auth.uid() where key = p_key;
  if not found then raise exception 'not_found: нет такой настройки'; end if;
end $$;

-- ---------------------------------------------------------------------
-- Дашборд
-- ---------------------------------------------------------------------
create function public.admin_dashboard() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  m0 timestamptz := private.month_start();
  m1 timestamptz := private.month_start(private.month_start() - interval '1 day');
  r jsonb;
begin
  perform private.require_staff();
  select jsonb_build_object(
    'collected_month', coalesce((select sum(amount) from public.donations where status = 'confirmed' and confirmed_at >= m0), 0),
    'collected_prev_month', coalesce((select sum(amount) from public.donations where status = 'confirmed' and confirmed_at >= m1 and confirmed_at < m0), 0),
    'online_share_month', (select round(100.0 * coalesce(sum(amount) filter (where method in ('elqr', 'monthly', 'auction')), 0) / nullif(sum(amount), 0))
                             from public.donations where status = 'confirmed' and confirmed_at >= m0),
    'expenses_month', coalesce((select sum(amount) from public.expenses where spent_at >= m0), 0),
    'collected_total', coalesce((select sum(amount) from public.donations where status = 'confirmed'), 0),
    'expenses_total', coalesce((select sum(amount) from public.expenses), 0),
    'moved_to_fund_total', coalesce((select sum(moved_to_fund) from public.fundraisers where status = 'removed'), 0),
    'active_fundraisers', (select count(*) from public.fundraisers where status = 'active'),
    'closed_fundraisers', (select count(*) from public.fundraisers where status = 'closed'),
    'users_total', (select count(*) from public.profiles),
    'new_users_month', (select count(*) from public.profiles where created_at >= m0),
    'donors_month', (select count(distinct user_id) from public.donations where status = 'confirmed' and confirmed_at >= m0),
    'active_subscriptions', (select count(*) from public.subscriptions where active),
    'queue', public.admin_queue_counts(),
    'monthly', (
      select jsonb_agg(jsonb_build_object('month', to_char(m, 'YYYY-MM'), 'income', inc, 'expense', exp) order by m)
        from (
          select m,
                 coalesce((select sum(amount) from public.donations
                            where status = 'confirmed' and confirmed_at >= m at time zone private.tz()
                              and confirmed_at < (m + interval '1 month') at time zone private.tz()), 0) as inc,
                 coalesce((select sum(amount) from public.expenses
                            where spent_at >= m at time zone private.tz()
                              and spent_at < (m + interval '1 month') at time zone private.tz()), 0) as exp
            from generate_series(date_trunc('month', now() at time zone private.tz()) - interval '5 months',
                                 date_trunc('month', now() at time zone private.tz()), interval '1 month') m
        ) s),
    'fundraisers', (
      select coalesce(jsonb_agg(to_jsonb(f) order by f.status, f.created_at desc), '[]')
        from (select id, title, status, goal, collected, paid_out, donors_count, complaints_count, under_review, urgent, created_at
                from public.fundraisers where status <> 'removed'
               order by status, created_at desc limit 30) f)
  ) into r;
  return r;
end $$;

-- ---------------------------------------------------------------------
-- Отчёт по дням: приход (засчитанные поступления) и расход за период.
--   p_from, p_to — дни включительно (по Бишкеку)
--   p_scope: all — всё; fund — только p_fundraiser; general — общий фонд
-- Итоги по дням и по сборам админка считает из этих строк и выгружает
-- в Excel.
-- ---------------------------------------------------------------------
create function public.admin_report(
  p_from date, p_to date, p_scope text default 'all', p_fundraiser uuid default null
) returns table (
  id uuid, op text, at timestamptz, day date, title text, method text, amount bigint,
  fundraiser_id uuid, fundraiser_title text, note text, by_name text
)
language plpgsql stable security definer set search_path = '' as $$
declare
  a timestamptz := p_from::timestamp at time zone private.tz();
  b timestamptz := (p_to + 1)::timestamp at time zone private.tz();
begin
  perform private.require_staff();
  if p_from is null or p_to is null or p_to < p_from then raise exception 'invalid: неверный период'; end if;
  if p_to - p_from > 1100 then raise exception 'invalid: период не больше 3 лет'; end if;
  if p_scope not in ('all', 'fund', 'general') then raise exception 'invalid: scope = all | fund | general'; end if;

  return query
    select d.id, 'in'::text, d.confirmed_at, (d.confirmed_at at time zone private.tz())::date,
           d.donor_label, d.method::text, d.amount, d.fundraiser_id, f.title, d.note,
           (select name from public.profiles where profiles.id = d.reviewed_by)
      from public.donations d left join public.fundraisers f on f.id = d.fundraiser_id
     where d.status = 'confirmed' and d.confirmed_at >= a and d.confirmed_at < b
       and (p_scope = 'all' or (p_scope = 'fund' and d.fundraiser_id = p_fundraiser)
            or (p_scope = 'general' and d.fundraiser_id is null))
    union all
    select e.id, 'out', e.spent_at, (e.spent_at at time zone private.tz())::date,
           e.note, e.kind::text, e.amount, e.fundraiser_id, f.title, e.note,
           (select name from public.profiles where profiles.id = e.created_by)
      from public.expenses e left join public.fundraisers f on f.id = e.fundraiser_id
     where e.spent_at >= a and e.spent_at < b
       and (p_scope = 'all' or (p_scope = 'fund' and e.fundraiser_id = p_fundraiser)
            or (p_scope = 'general' and e.fundraiser_id is null))
    order by 3 desc;
end $$;
