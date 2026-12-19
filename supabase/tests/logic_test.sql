-- =====================================================================
-- Тесты логики и прав. Запуск: supabase/tests/run.sh
-- Каждый блок: «войти» под ролью, сделать действие, проверить результат.
-- Любая ошибка останавливает прогон (ON_ERROR_STOP).
-- =====================================================================
\set owner   '''00000000-0000-0000-0000-000000000001'''
\set editor  '''00000000-0000-0000-0000-000000000002'''
\set viewer  '''00000000-0000-0000-0000-000000000003'''
\set nurlan  '''00000000-0000-0000-0000-000000000011'''
\set gulzat  '''00000000-0000-0000-0000-000000000012'''
\set timur   '''00000000-0000-0000-0000-000000000013'''
\set asel    '''00000000-0000-0000-0000-000000000014'''
\set company '''00000000-0000-0000-0000-000000000016'''
\set erlan   '''00000000-0000-0000-0000-000000000021'''
\set aigul   '''00000000-0000-0000-0000-000000000031'''
\set kanat   '''00000000-0000-0000-0000-000000000032'''
\set aibek   '''f0000000-0000-0000-0000-000000000001'''
\set tokto   '''f0000000-0000-0000-0000-000000000002'''
\set saira   '''f0000000-0000-0000-0000-000000000003'''
\set naryn   '''f0000000-0000-0000-0000-000000000005'''
\set lot1    '''a0000000-0000-0000-0000-000000000001'''

-- Ожидаем ошибку: текст должен начинаться с кода.
create function pg_temp.expect_error(q text, code text) returns void language plpgsql as $$
begin
  begin
    execute q;
  exception when others then
    if sqlerrm not ilike code || '%' then
      raise exception 'ожидали «%», получили «%» (%)', code, sqlerrm, q;
    end if;
    return;
  end;
  raise exception 'ожидали ошибку «%», но запрос прошёл: %', code, q;
end $$;

create function pg_temp.ok(cond boolean, msg text) returns void language plpgsql as $$
begin
  if cond is not true then raise exception 'FAIL: %', msg; end if;
  raise notice 'ok: %', msg;
end $$;

create function pg_temp.act(uid text) returns void language sql as $$
  select set_config('request.jwt.claim.sub', coalesce(uid, ''), false)
$$;

grant execute on function pg_temp.expect_error(text, text), pg_temp.ok(boolean, text), pg_temp.act(text)
  to anon, authenticated, service_role;

\echo '--- 1. Seed: счётчики посчитаны триггерами'
select pg_temp.ok(collected = 186000 and donors_count = 5 and paid_out = 120000, 'Айбек: 186 000, 5 помощей, выплачено 120 000')
  from fundraisers where id = :aibek;
select pg_temp.ok(status = 'closed' and close_reason = 'goal_reached', 'Нарын собран — закрыт автоматически')
  from fundraisers where id = :naryn;
select pg_temp.ok(total_donated = 180000 and donor_status(total_donated) = 'seitek', 'Нурлан: 180 000 → Сейтек')
  from profiles where id = :nurlan;
select pg_temp.ok((select count(*) from notifications where title like 'Сбор закрыт%') >= 2, 'Помогавшим пришло «сбор закрыт»');
select pg_temp.ok(donor_status(50000) = 'krasavchik' and donor_status(50001) = 'seitek'
                  and volunteer_status(200) = 'semetei' and volunteer_status(201) = 'manas', 'Пороги статусов — строго больше');

\echo '--- 2. Рейтинг'
set role anon;
select pg_temp.ok(name = 'ОсОО «Ала-Тоо Строй»' and value = 250000 and status = 'semetei', 'Рейтинг за всё время: компания первая')
  from rating('donors', 'all', 'all') where place = 1;
select pg_temp.ok(not exists (select 1 from rating('donors', 'all', 'male') where gender <> 'male'), 'Разрез «мужчины»');
select pg_temp.ok((select name from rating('volunteers', 'all') where place = 1) = 'Айпери Ж.', 'Волонтёры за всё время');
reset role;
update profiles set show_name = false where id = '00000000-0000-0000-0000-000000000023';
set role anon;
select pg_temp.ok((select name from rating('volunteers', 'all') where place = 1) = 'Пери', 'Скрыл имя — в рейтинге псевдоним');
reset role;
update profiles set show_name = true where id = '00000000-0000-0000-0000-000000000023';

\echo '--- 3. Гость видит публичное, но не личное'
set role anon;
select pg_temp.ok((select count(*) from fundraisers) = 6, 'Гость видит сборы');
select pg_temp.ok((select count(*) from profiles) = 0, 'Гость не видит профили (телефоны)');
select pg_temp.ok((select count(*) from expenses) = 0, 'Гость не видит расходы');
select pg_temp.ok((select count(*) from public_profiles) > 0, 'Гость видит публичные профили');
select pg_temp.expect_error('select me()', 'permission denied');
reset role;

\echo '--- 4. Клиент не может подделать деньги и статусы'
set role authenticated;
select pg_temp.act(:timur);
select pg_temp.expect_error('update profiles set total_donated = 9999999 where id = auth.uid()', 'permission denied');
select pg_temp.expect_error('update profiles set blocked = false where id = auth.uid()', 'permission denied');
update profiles set about = 'Люблю помогать' where id = auth.uid();
select pg_temp.ok((select about from profiles where id = auth.uid()) = 'Люблю помогать', 'Свои поля профиля менять можно');
update fundraisers set collected = 1 where id = :aibek;  -- RLS: 0 строк
select pg_temp.expect_error($q$insert into donations (fundraiser_id, amount, method, status) values ('f0000000-0000-0000-0000-000000000001', 100000, 'elqr', 'confirmed')$q$, 'forbidden');
insert into donations (fundraiser_id, amount, method, status, bank_name) values (:aibek, 3000, 'receipt', 'pending', 'Optima');
select pg_temp.expect_error($q$update donations set status = 'confirmed' where user_id = auth.uid()$q$, 'permission denied');
insert into applications (full_name, city, category, story, goal, status) values ('Тимур', 'Бишкек', 'study', 'Очень длинная история, больше двадцати символов', 5000, 'approved');
reset role;
select pg_temp.ok(collected = 186000, 'Клиент не изменил собранное') from fundraisers where id = :aibek;
select pg_temp.ok(status = 'pending', 'Заявка клиента создана «на проверке», не «одобрена»')
  from applications where user_id = :timur;

set role authenticated;
select pg_temp.act(:editor);
select pg_temp.expect_error($q$update fundraisers set collected = 0 where id = 'f0000000-0000-0000-0000-000000000001'$q$, 'forbidden');
update fundraisers set story = story || ' Обновлено.' where id = :aibek;
delete from fundraisers where id = :aibek;  -- политики на удаление нет: 0 строк
reset role;
select pg_temp.ok(exists (select 1 from fundraisers where id = :aibek), 'Сбор нельзя удалить строкой (только через RPC)');
select pg_temp.ok(exists (select 1 from audit_log where entity = 'fundraisers' and actor = :editor), 'Правка сотрудника попала в журнал');

\echo '--- 5. Оплата ELQR: создать → вебхук → засчитать (идемпотентно)'
set role authenticated;
select pg_temp.act(:timur);
create temp table t_pay as select * from create_payment('donation', 1000, :aibek, null, false);
grant select on t_pay to service_role, postgres;
select pg_temp.ok(helping_now(:aibek) >= 1, '«Сейчас помогают» видит открытый QR');
select pg_temp.expect_error($q$select payment_succeeded((select id from t_pay), 'x', 1000, '{}')$q$, 'permission denied');
reset role;
set role service_role;
select payment_succeeded((select id from t_pay), 'elqr-1', 1000, '{"ok": true}');
select payment_succeeded((select id from t_pay), 'elqr-1', 1000, '{"ok": true}');
reset role;
select pg_temp.ok(collected = 187000 and donors_count = 6, 'Сбор +1000 ровно один раз') from fundraisers where id = :aibek;
select pg_temp.ok(total_donated = 16000 and last_amount = 1000, 'Тимуру засчитано, сумма запомнена') from profiles where id = :timur;
select pg_temp.ok(exists (select 1 from notifications where user_id = :timur and kind = 'thanks' and body like '%+10 лепёшек%'), 'Благодарность с лепёшками');

\echo '--- 6. Сбор собран → закрыт; в закрытый платить нельзя'
set role authenticated;
select pg_temp.act(:asel);
create temp table t_pay2 as select * from create_payment('donation', 4000, :saira, null, false);
grant select on t_pay2 to service_role, postgres;
reset role;
select payment_succeeded((select id from t_pay2), 'elqr-2', 4000);
select pg_temp.ok(status = 'closed' and close_reason = 'goal_reached', 'Сайра: 20 000 из 20 000 → закрыт') from fundraisers where id = :saira;
set role authenticated;
select pg_temp.act(:asel);
select pg_temp.expect_error($q$select create_payment('donation', 500, 'f0000000-0000-0000-0000-000000000003')$q$, 'fundraiser_closed');
select pg_temp.expect_error($q$select create_payment('donation', 1)$q$, 'invalid');
reset role;

\echo '--- 7. Жалобы: одна на сбор; пороги'
update settings set value = '2' where key = 'complaints_review_threshold';
update settings set value = '3' where key = 'complaints_remove_threshold';
set role authenticated;
select pg_temp.act(:nurlan);
insert into complaints (fundraiser_id, reason) values (:tokto, 'fraud');
select pg_temp.expect_error($q$insert into complaints (fundraiser_id, reason) values ('f0000000-0000-0000-0000-000000000002', 'fraud')$q$, 'duplicate key');
select pg_temp.act(:gulzat);  insert into complaints (fundraiser_id, reason) values (:tokto, 'fraud');
select pg_temp.act(:timur);   insert into complaints (fundraiser_id, reason) values (:tokto, 'fraud');
reset role;
select pg_temp.ok(under_review and status = 'active', '3 жалобы > 2 → на проверке') from fundraisers where id = :tokto;
set role authenticated;
select pg_temp.act(:asel);    insert into complaints (fundraiser_id, reason) values (:tokto, 'fraud');
reset role;
select pg_temp.ok(status = 'removed' and removed_reason = 'complaints' and moved_to_fund = 70000, '4 жалобы > 3 → удалён, 70 000 в фонд')
  from fundraisers where id = :tokto;
select pg_temp.ok(not exists (select 1 from complaints where fundraiser_id = :tokto and not resolved), 'Жалобы закрыты');
set role anon;
select pg_temp.ok(not exists (select 1 from fundraisers where id = :tokto), 'Удалённый сбор не виден гостю');
reset role;
update settings set value = '100' where key = 'complaints_review_threshold';
update settings set value = '1000' where key = 'complaints_remove_threshold';

\echo '--- 8. Модерация: 2 предупреждения, потом блокировка'
set role authenticated;
select pg_temp.act(:editor);
select pg_temp.ok((warn_user(:kanat, 'Спам')->>'warnings')::int = 2, 'Второе предупреждение');
select pg_temp.ok((warn_user(:kanat, 'Опять спам')->>'blocked')::boolean, 'Третье нарушение → блокировка');
select pg_temp.expect_error($q$select warn_user('00000000-0000-0000-0000-000000000001')$q$, 'forbidden');
select pg_temp.expect_error($q$select block_user('00000000-0000-0000-0000-000000000003')$q$, 'forbidden');
select pg_temp.act(:kanat);
select pg_temp.expect_error($q$select place_bid('a0000000-0000-0000-0000-000000000001', 999999)$q$, 'blocked');
select pg_temp.expect_error($q$insert into comments (fundraiser_id, text) values ('f0000000-0000-0000-0000-000000000001', 'спам')$q$, 'new row violates');
select pg_temp.act(:viewer);
select pg_temp.expect_error($q$select unblock_user('00000000-0000-0000-0000-000000000032')$q$, 'forbidden');
select pg_temp.act(:editor);
select unblock_user(:kanat);
reset role;
select pg_temp.ok(not blocked and warnings = 0, 'Разблокирован, предупреждения обнулены') from profiles where id = :kanat;
select pg_temp.ok((select count(*) from moderation_events where user_id = :kanat) = 4, 'Журнал модерации');

\echo '--- 9. Аукцион'
set role authenticated;
select pg_temp.act(:gulzat);
select pg_temp.expect_error($q$select place_bid('a0000000-0000-0000-0000-000000000001', 45500)$q$, 'too_low');
select place_bid(:lot1, 46000);
reset role;
select pg_temp.ok(exists (select 1 from notifications where user_id = :company and title = 'Вашу ставку перебили'), 'Прошлому лидеру — «перебили»');
set role authenticated;
select pg_temp.act(:editor);
select finish_lot(:lot1);
select pg_temp.act(:nurlan);
select pg_temp.expect_error($q$select create_payment('auction', null, null, 'a0000000-0000-0000-0000-000000000001')$q$, 'forbidden');
select pg_temp.act(:gulzat);
create temp table t_lot as select * from create_payment('auction', null, null, :lot1);
grant select on t_lot to service_role, postgres;
reset role;
select pg_temp.ok(amount = 46000 and fundraiser_id = :aibek, 'Платёж победителя: цена лота, деньги в сбор') from t_lot;
select payment_succeeded((select id from t_lot), 'elqr-3', 46000);
select pg_temp.ok(status = 'paid', 'Лот оплачен') from auction_lots where id = :lot1;
select pg_temp.ok(method = 'auction' and status = 'confirmed', 'Поступление «аукцион»') from donations where lot_id = :lot1;

\echo '--- 10. Заявка нуждающегося → сбор'
set role authenticated;
select pg_temp.act(:viewer);
select pg_temp.expect_error($q$select review_application((select id from applications where user_id = '00000000-0000-0000-0000-000000000031'), 'approved')$q$, 'forbidden');
select pg_temp.act(:editor);
select pg_temp.expect_error($q$select review_application((select id from applications where user_id = '00000000-0000-0000-0000-000000000031'), 'need_info')$q$, 'invalid');
select review_application((select id from applications where user_id = :aigul), 'need_info', 'Пришлите справку с печатью');
select pg_temp.act(:aigul);
update applications set story = story || ' Справка приложена.' where user_id = auth.uid();
select pg_temp.ok((select status from applications where user_id = auth.uid()) = 'pending', 'Дослала — снова на проверке');
select pg_temp.act(:editor);
select review_application((select id from applications where user_id = :aigul), 'approved', '', '{"urgent": true}');
reset role;
select pg_temp.ok(f.beneficiary_id = :aigul and f.urgent and f.title = 'Айгуль, 41 год' and a.fundraiser_id = f.id, 'Сбор создан из заявки')
  from applications a join fundraisers f on f.application_id = a.id where a.user_id = :aigul;
select pg_temp.ok(exists (select 1 from notifications where user_id is null and title = 'Новый сбор: Айгуль, 41 год'), 'Всем — «новый сбор»');

\echo '--- 11. Чеки, вещи, волонтёры'
set role authenticated;
select pg_temp.act(:editor);
select review_receipt((select id from donations where user_id = :timur and status = 'pending' and fundraiser_id = :aibek), 'confirmed', '', 2500);
select accept_item((select id from item_offers where user_id = :gulzat), 7000);
select review_volunteer_claim((select id from volunteer_claims where user_id = :erlan), 'approved');
reset role;
select pg_temp.ok(total_donated = 16000 + 2500, 'Чек засчитан с исправленной суммой') from profiles where id = :timur;
select pg_temp.ok(total_donated = 30000 + 46000 + 7000, 'Вещь оценена → в рейтинг') from profiles where id = :gulzat;
select pg_temp.ok(volunteer_projects = 13 and volunteer_status(volunteer_projects) = 'seitek', 'Волонтёр: 13 проектов → Сейтек') from profiles where id = :erlan;
set role authenticated;
select pg_temp.act(:editor);
select reject_item((select id from item_offers where user_id = :gulzat), 'Вещь не привезли');
reset role;
select pg_temp.ok(total_donated = 30000 + 46000, 'Отклонённая вещь — оценка отменена') from profiles where id = :gulzat;

\echo '--- 12. Лепёшки и партнёры'
set role authenticated;
select pg_temp.act(:timur);
select pg_temp.ok((me()->>'nan_balance')::int = 185, 'Тимур: 18 500 сом = 185 лепёшек');
select redeem((select id from partners where name like 'Фитнес%'));
select pg_temp.ok((me()->>'nan_balance')::int = 165, 'Минус 20 после обмена');
select pg_temp.act(:kanat);
select pg_temp.expect_error($q$select redeem((select id from partners where name like 'Фитнес%'))$q$, 'not_enough_nan');
reset role;

\echo '--- 13. Сотрудники'
set role authenticated;
select pg_temp.act(:editor);
select pg_temp.expect_error($q$select set_staff('00000000-0000-0000-0000-000000000013', 'editor')$q$, 'forbidden');
select pg_temp.act(:owner);
select pg_temp.ok((select id from find_user_by_phone('+996 700 333 333')) = :timur::uuid, 'Поиск по номеру в любом формате');
select set_staff(:timur, 'viewer');
select pg_temp.expect_error($q$select remove_staff('00000000-0000-0000-0000-000000000001')$q$, 'conflict');
select pg_temp.expect_error($q$select set_staff('00000000-0000-0000-0000-000000000001', 'editor')$q$, 'conflict');
select remove_staff(:timur);
reset role;

\echo '--- 14. Отчёты и дашборд'
set role authenticated;
select pg_temp.act(:viewer);
select pg_temp.ok((admin_dashboard()->>'active_fundraisers')::int >= 1, 'Дашборд для «только просмотр»');
select pg_temp.ok((select sum(amount) filter (where op = 'in') from admin_report(current_date - 30, current_date)) > 0, 'Отчёт по дням: приход');
select pg_temp.ok((select count(*) from admin_report(current_date - 30, current_date, 'general') where fundraiser_id is not null) = 0, 'Фильтр «общий фонд»');
select pg_temp.expect_error($q$select close_fundraiser('f0000000-0000-0000-0000-000000000001')$q$, 'forbidden');
select pg_temp.act(:timur);
select pg_temp.expect_error('select admin_dashboard()', 'forbidden');
select pg_temp.ok((select count(*) from expenses) = 0, 'Обычный пользователь не видит расходы');
select pg_temp.act(:editor);
select add_fundraiser_report(:aibek, 'Лекарства на месяц', 15000);
reset role;
select pg_temp.ok(paid_out = 135000, 'Отчёт с суммой = расход «выплата»') from fundraisers where id = :aibek;

\echo '--- 15. Уведомления'
set role authenticated;
select pg_temp.act(:timur);
select pg_temp.ok(unread_count() > 0, 'Есть непрочитанные');
select mark_notifications_read();
select pg_temp.ok(unread_count() = 0, 'Все прочитаны');
reset role;

\echo '--- 16. Фоновые задачи'
update auction_lots set starts_at = now() - interval '1 day', ends_at = now() - interval '1 minute' where id = 'a0000000-0000-0000-0000-000000000002';
select private.tick();
select pg_temp.ok(status = 'ended' and winner_id = :company and final_price = 62000, 'Торги завершились по времени')
  from auction_lots where id = 'a0000000-0000-0000-0000-000000000002';
update subscriptions set day = extract(day from now() at time zone 'Asia/Bishkek'), last_reminded_on = null where user_id = :asel;
select pg_temp.ok(private.daily() = 1, 'Напоминание о ежемесячной помощи');
select pg_temp.ok(private.daily() = 0, 'Второй раз за день не напоминает');

\echo '--- 17. Ежемесячная помощь через ELQR'
set role authenticated;
select pg_temp.act(:asel);
create temp table t_m as select * from create_payment('monthly');
grant select on t_m to service_role, postgres;
reset role;
select payment_succeeded((select id from t_m), 'elqr-4', 1000);
select pg_temp.ok(method = 'monthly', 'Поступление «ежемесячно»') from donations where payment_id = (select id from t_m);

\echo 'ВСЕ ТЕСТЫ ПРОШЛИ'
