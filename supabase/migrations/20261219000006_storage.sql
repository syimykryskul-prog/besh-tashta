-- =====================================================================
-- Беш Ташта · 6/7 · Хранилище файлов (Supabase Storage)
-- =====================================================================
-- Два бакета:
--   public  — видно всем по прямой ссылке:
--             fundraisers/<fundraiser_id>/…  обложки и фото сбора
--             reports/<fundraiser_id>/…      фото, чеки и видео отчёта
--             lots/<lot_id>/…                фото лотов аукциона
--             news/<news_id>/…               картинки новостей
--             partners/<partner_id>/…        логотипы партнёров
--             avatars/<user_id>/…            фото профиля (пишет сам пользователь)
--   private — только автору и сотрудникам (ссылки — signed URL):
--             <user_id>/applications/<id>/…  документы, фото, видео заявки
--             <user_id>/receipts/<id>/…      чеки переводов
--             <user_id>/items/<id>/…         фото вещей
--             <user_id>/volunteer/<id>/…     фото участия
--             staff/expenses/<id>/…          чеки расходов (пишут сотрудники)
-- Каждый загруженный файл записывается в public.attachments.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('public', 'public', true, 200 * 1024 * 1024,
   array['image/jpeg', 'image/png', 'image/webp', 'image/heic', 'video/mp4', 'video/quicktime', 'application/pdf']),
  ('private', 'private', false, 100 * 1024 * 1024,
   array['image/jpeg', 'image/png', 'image/webp', 'image/heic', 'video/mp4', 'video/quicktime', 'application/pdf'])
on conflict (id) do nothing;

-- public
create policy bt_public_read on storage.objects for select
  using (bucket_id = 'public');

create policy bt_public_staff_write on storage.objects for insert
  with check (bucket_id = 'public' and private.can_edit());
create policy bt_public_staff_update on storage.objects for update
  using (bucket_id = 'public' and private.can_edit());
create policy bt_public_staff_delete on storage.objects for delete
  using (bucket_id = 'public' and private.can_edit());

create policy bt_avatar_write on storage.objects for insert
  with check (bucket_id = 'public' and (storage.foldername(name))[1] = 'avatars'
              and (storage.foldername(name))[2] = auth.uid()::text and private.is_active_user());
create policy bt_avatar_update on storage.objects for update
  using (bucket_id = 'public' and (storage.foldername(name))[1] = 'avatars'
         and (storage.foldername(name))[2] = auth.uid()::text);
create policy bt_avatar_delete on storage.objects for delete
  using (bucket_id = 'public' and (storage.foldername(name))[1] = 'avatars'
         and (storage.foldername(name))[2] = auth.uid()::text);

-- private
create policy bt_private_read on storage.objects for select
  using (bucket_id = 'private' and ((storage.foldername(name))[1] = auth.uid()::text or private.is_staff()));

create policy bt_private_write on storage.objects for insert
  with check (bucket_id = 'private' and (
    ((storage.foldername(name))[1] = auth.uid()::text and private.is_active_user())
    or private.can_edit()));

create policy bt_private_delete on storage.objects for delete
  using (bucket_id = 'private' and ((storage.foldername(name))[1] = auth.uid()::text or private.can_edit()));
