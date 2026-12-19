-- =====================================================================
-- Беш Ташта · 5/7 · Права доступа (RLS) и привилегии
-- =====================================================================
-- Правило: всё, что меняет деньги, статусы и счётчики, идёт через RPC
-- (security definer). Прямо в таблицы клиент пишет только своё и только
-- то, что потом проверит администратор.
--
-- Роли запросов: anon (гость), authenticated (вошёл по SMS),
-- service_role (Edge Functions, обходит RLS).

-- ---------------------------------------------------------------------
-- Привилегии по умолчанию: закрыть всё, открыть нужное
-- ---------------------------------------------------------------------
revoke all on all tables in schema public from anon, authenticated;
revoke all on all functions in schema public from public, anon, authenticated;
revoke all on all functions in schema private from public, anon, authenticated;

grant select on all tables in schema public to anon, authenticated;
grant all on all tables in schema public to service_role;
grant usage, select on all sequences in schema public to service_role;

-- Помощники, которые используются внутри политик RLS.
grant execute on function
  private.staff_role(), private.is_staff(), private.can_edit(), private.is_owner(),
  private.is_active_user(), private.is_trusted(), private.display_name(public.profiles),
  private.setting(text), private.setting_int(text), private.tz(), private.month_start(timestamptz)
to anon, authenticated;

-- Гостю и пользователю — публичные функции.
grant execute on function
  public.donor_status(bigint), public.volunteer_status(int), public.nan_for(bigint),
  public.phone_digits(text), public.rating(text, text, text, int), public.helping_now(uuid)
to anon, authenticated;

grant execute on function
  public.me(), public.unread_count(), public.mark_notifications_read(uuid[]),
  public.create_payment(public.payment_purpose, bigint, uuid, uuid, boolean),
  public.place_bid(uuid, bigint), public.redeem(uuid), public.delete_comment(uuid),
  public.set_subscription(bigint, int, uuid), public.cancel_subscription(),
  -- админские сами проверяют права внутри
  public.admin_queue_counts(), public.admin_dashboard(),
  public.admin_report(date, date, text, uuid),
  public.review_application(uuid, public.review_status, text, jsonb),
  public.review_payout_details(uuid, public.review_status, text),
  public.review_receipt(uuid, public.donation_status, text, bigint),
  public.cancel_donation(uuid, text),
  public.admin_add_income(bigint, uuid, public.income_method, uuid, text, text, boolean),
  public.review_volunteer_claim(uuid, public.review_status, text),
  public.review_service_offer(uuid, public.review_status, text),
  public.accept_item(uuid, bigint, text), public.deliver_item(uuid), public.reject_item(uuid, text),
  public.close_fundraiser(uuid), public.reopen_fundraiser(uuid), public.set_fundraiser_goal(uuid, bigint),
  public.admin_remove_fundraiser(uuid, text), public.clear_complaints(uuid, text),
  public.add_fundraiser_report(uuid, text, bigint, text, public.expense_kind),
  public.warn_user(uuid, text), public.block_user(uuid, text), public.unblock_user(uuid, text),
  public.find_user_by_phone(text), public.set_staff(uuid, public.staff_role), public.remove_staff(uuid),
  public.finish_lot(uuid), public.cancel_lot(uuid, text),
  public.broadcast(text, text, text, text, uuid, jsonb),
  public.update_setting(text, jsonb)
to authenticated;

-- Только для сервера (вебхук банка).
grant execute on function
  public.payment_succeeded(uuid, text, bigint, jsonb),
  public.payment_failed(uuid, public.payment_status, jsonb)
to service_role;
grant execute on all functions in schema public to service_role;
grant execute on all functions in schema private to service_role;

-- Профиль: пользователь меняет только «свои» поля, счётчики — нет.
grant update (name, nickname, city, gender, about, avatar_path, inn, contact_person,
              is_donor, is_volunteer, is_needy, show_name, lang, onboarded)
  on public.profiles to authenticated;

-- Что клиент может вставлять сам (дальше решает RLS).
grant insert on public.applications, public.payout_details, public.comments, public.complaints,
                public.item_offers, public.service_offers, public.volunteer_claims,
                public.donations, public.attachments, public.push_tokens, public.notification_reads
  to authenticated;
grant update (full_name, age, city, category, story, goal, contact_phone, status) on public.applications to authenticated;
grant update (token, platform, updated_at) on public.push_tokens to authenticated;
grant delete on public.push_tokens, public.attachments to authenticated;
-- Подписка меняется через set_subscription / cancel_subscription.

-- Таблицы, которые сотрудники («изменение») правят прямо из форм админки.
grant insert, update, delete on public.fundraisers, public.budget_lines, public.fundraiser_needs,
                                public.fundraiser_reports, public.expenses, public.news, public.partners,
                                public.drop_points, public.auction_lots
  to authenticated;
grant update (used_at) on public.redemptions to authenticated;

-- Таблицы, которые гостю видеть не нужно совсем.
revoke select on public.audit_log, public.moderation_events, public.payments, public.push_tokens,
                 public.redemptions, public.notification_reads, public.staff
  from anon;

-- ---------------------------------------------------------------------
-- Включаем RLS везде
-- ---------------------------------------------------------------------
do $$
declare t text;
begin
  for t in select tablename from pg_tables where schemaname = 'public' loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- settings: читают все (приложению нужны пороги), меняет владелец через RPC.
create policy settings_read on public.settings for select using (true);

-- profiles
create policy profiles_read on public.profiles for select
  using (id = auth.uid() or private.is_staff());
create policy profiles_update_own on public.profiles for update
  using (id = auth.uid()) with check (id = auth.uid());

-- staff
create policy staff_read on public.staff for select
  using (user_id = auth.uid() or private.is_staff());

create policy moderation_read on public.moderation_events for select
  using (user_id = auth.uid() or private.is_staff());

-- applications
create policy applications_read on public.applications for select
  using (user_id = auth.uid() or private.is_staff());
create policy applications_insert on public.applications for insert
  with check (user_id = auth.uid() and private.is_active_user());
create policy applications_update on public.applications for update
  using (user_id = auth.uid() and status in ('pending', 'need_info') and private.is_active_user())
  with check (user_id = auth.uid());

-- fundraisers: удалённые видят только сотрудники.
create policy fundraisers_read on public.fundraisers for select
  using (status <> 'removed' or private.is_staff());
create policy fundraisers_insert on public.fundraisers for insert with check (private.can_edit());
create policy fundraisers_update on public.fundraisers for update using (private.can_edit()) with check (private.can_edit());
-- Удалять строки нельзя — только «удалить» через RPC (деньги уходят в фонд).

create policy budget_read on public.budget_lines for select
  using (exists (select 1 from public.fundraisers f where f.id = fundraiser_id and (f.status <> 'removed' or private.is_staff())));
create policy budget_write on public.budget_lines for all using (private.can_edit()) with check (private.can_edit());

create policy needs_read on public.fundraiser_needs for select using (true);
create policy needs_write on public.fundraiser_needs for all using (private.can_edit()) with check (private.can_edit());

create policy reports_read on public.fundraiser_reports for select
  using (exists (select 1 from public.fundraisers f where f.id = fundraiser_id and (f.status <> 'removed' or private.is_staff())));
create policy reports_write on public.fundraiser_reports for all using (private.can_edit()) with check (private.can_edit());

-- payout_details: нуждающийся по своему сбору и сотрудники.
create policy payout_read on public.payout_details for select
  using (private.is_staff() or submitted_by = auth.uid()
         or exists (select 1 from public.fundraisers f where f.id = fundraiser_id and f.beneficiary_id = auth.uid()));
create policy payout_insert on public.payout_details for insert
  with check (private.is_active_user() and (private.can_edit()
    or exists (select 1 from public.fundraisers f where f.id = fundraiser_id and f.beneficiary_id = auth.uid())));

-- expenses: только сотрудники.
create policy expenses_read on public.expenses for select using (private.is_staff());
create policy expenses_write on public.expenses for all using (private.can_edit()) with check (private.can_edit());

-- comments: читать через comments_feed; в таблице — свои и сотрудникам.
create policy comments_read on public.comments for select
  using (user_id = auth.uid() or private.is_staff());
create policy comments_insert on public.comments for insert
  with check (user_id = auth.uid() and private.is_active_user()
              and exists (select 1 from public.fundraisers f where f.id = fundraiser_id and f.status <> 'removed'));

-- complaints: одна на сбор (unique), только на опубликованный сбор.
create policy complaints_read on public.complaints for select
  using (user_id = auth.uid() or private.is_staff());
create policy complaints_insert on public.complaints for insert
  with check (user_id = auth.uid() and private.is_active_user()
              and exists (select 1 from public.fundraisers f where f.id = fundraiser_id and f.status <> 'removed'));

-- subscriptions: только через RPC; читать свою.
create policy subscriptions_read on public.subscriptions for select
  using (user_id = auth.uid() or private.is_staff());

-- auction: лоты и ставки видят все.
create policy lots_read on public.auction_lots for select using (true);
create policy lots_write on public.auction_lots for insert with check (private.can_edit());
create policy lots_update on public.auction_lots for update using (private.can_edit()) with check (private.can_edit());
create policy lots_delete on public.auction_lots for delete using (private.can_edit() and bids_count = 0);
create policy bids_read on public.bids for select using (user_id = auth.uid() or private.is_staff());

-- payments: свои и сотрудникам.
create policy payments_read on public.payments for select
  using (user_id = auth.uid() or private.is_staff());

-- item_offers / service_offers / volunteer_claims
create policy items_read on public.item_offers for select using (user_id = auth.uid() or private.is_staff());
create policy items_insert on public.item_offers for insert with check (user_id = auth.uid() and private.is_active_user());

create policy services_read on public.service_offers for select
  using (user_id = auth.uid() or private.is_staff() or (status = 'approved' and auth.uid() is not null));
create policy services_insert on public.service_offers for insert with check (user_id = auth.uid() and private.is_active_user());

create policy claims_read on public.volunteer_claims for select using (user_id = auth.uid() or private.is_staff());
create policy claims_insert on public.volunteer_claims for insert with check (user_id = auth.uid() and private.is_active_user());

-- donations: свои и сотрудникам. Сам клиент вставляет только чек (триггер).
create policy donations_read on public.donations for select using (user_id = auth.uid() or private.is_staff());
create policy donations_insert on public.donations for insert
  with check (user_id = auth.uid() and method = 'receipt' and status = 'pending' and private.is_active_user()
              and (fundraiser_id is null
                   or exists (select 1 from public.fundraisers f where f.id = fundraiser_id and f.status <> 'removed')));

-- partners / redemptions / drop_points
create policy partners_read on public.partners for select using (active or private.is_staff());
create policy partners_write on public.partners for all using (private.can_edit()) with check (private.can_edit());
create policy redemptions_read on public.redemptions for select using (user_id = auth.uid() or private.is_staff());
create policy redemptions_use on public.redemptions for update using (private.can_edit()) with check (private.can_edit());
create policy drops_read on public.drop_points for select using (active or private.is_staff());
create policy drops_write on public.drop_points for all using (private.can_edit()) with check (private.can_edit());

-- news: опубликованные — всем, черновики — сотрудникам.
create policy news_read on public.news for select
  using ((published_at is not null and published_at <= now()) or private.is_staff());
create policy news_write on public.news for all using (private.can_edit()) with check (private.can_edit());

-- notifications: свои и рассылки.
create policy notifications_read on public.notifications for select
  using (user_id is null or user_id = auth.uid() or private.is_staff());
create policy reads_own on public.notification_reads for select using (user_id = auth.uid());
create policy reads_insert on public.notification_reads for insert with check (user_id = auth.uid());

create policy push_own on public.push_tokens for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- attachments: у публичных записей (сбор, отчёт, лот, новость) — всем;
-- у личных (заявка, чек, вещь, участие, расход) — автору и сотрудникам.
create policy attachments_read on public.attachments for select using (
  (bucket = 'public' and (fundraiser_id is not null or report_id is not null or lot_id is not null or news_id is not null))
  or uploaded_by = auth.uid()
  or private.is_staff()
);
create policy attachments_insert on public.attachments for insert with check (
  uploaded_by = auth.uid() and private.is_active_user() and (
    -- клиент прикрепляет к своим записям (в свою папку private/<uid>/...)
    (bucket = 'private' and split_part(path, '/', 1) = auth.uid()::text and (
         exists (select 1 from public.applications a where a.id = application_id and a.user_id = auth.uid() and a.status in ('pending', 'need_info'))
      or exists (select 1 from public.donations d where d.id = donation_id and d.user_id = auth.uid() and d.status = 'pending')
      or exists (select 1 from public.item_offers o where o.id = item_offer_id and o.user_id = auth.uid() and o.state = 'pending')
      or exists (select 1 from public.volunteer_claims c where c.id = volunteer_claim_id and c.user_id = auth.uid() and c.status = 'pending')))
    -- сотрудник — к чему угодно
    or private.can_edit()
  )
);
create policy attachments_delete on public.attachments for delete using (
  private.can_edit()
  or (uploaded_by = auth.uid() and (
       exists (select 1 from public.applications a where a.id = application_id and a.status in ('pending', 'need_info'))
    or exists (select 1 from public.donations d where d.id = donation_id and d.status = 'pending')
    or exists (select 1 from public.item_offers o where o.id = item_offer_id and o.state = 'pending')))
);

-- audit_log: только сотрудники.
create policy audit_read on public.audit_log for select using (private.is_staff());

-- Представления (работают с правами владельца — сами отсекают лишнее).
grant select on public.public_profiles, public.comments_feed, public.bids_feed to anon, authenticated;
