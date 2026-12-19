import { sb } from "../lib/supabase";
import { must, rpc, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { dt, fromLocalInput, toLocalInput } from "../lib/format";
import { publicUrl, uploadFiles } from "../lib/storage";
import type { News as NewsRow } from "../lib/types";
import { Button, Card, Empty, Header, Loading, Pill, toStr, useForm, type Field } from "../components/ui";

const fields: Field[] = [
  { name: "title", label: "Заголовок (рус.)", required: true }, { name: "title_ky", label: "Заголовок (кырг.)" },
  { name: "text", label: "Текст (рус.)", type: "textarea", required: true }, { name: "text_ky", label: "Текст (кырг.)", type: "textarea" },
  { name: "published_at", label: "Опубликовать", type: "datetime", hint: "Пусто — черновик. Время в будущем — отложенная публикация. При публикации всем уходит уведомление." },
  { name: "files", label: "Картинка", type: "files", accept: "image/*" },
];

export function News() {
  const { canEdit } = useAuth();
  const form = useForm();
  const q = useData(["news"], async () => must(await sb.from("news").select("*").order("created_at", { ascending: false }).limit(100)) as NewsRow[]);
  const payload = (v: Record<string, unknown>) => ({
    title: String(v.title), title_ky: toStr(v.title_ky), text: String(v.text), text_ky: toStr(v.text_ky), published_at: fromLocalInput(String(v.published_at ?? "")),
  });
  async function cover(id: string, v: Record<string, unknown>) {
    const files = (v.files as File[]) ?? [];
    if (!files.length) return;
    const [p] = await uploadFiles(files.slice(0, 1), "public", `news/${id}`, { news_id: id });
    must(await sb.from("news").update({ cover_path: p }).eq("id", id));
  }
  const create = useAction(async (v: Record<string, unknown>) => {
    const { data, error } = await sb.from("news").insert(payload(v)).select("id").single();
    if (error) throw error;
    await cover(data.id, v);
  }, "Новость сохранена");
  const edit = useAction(async (a: { id: string; v: Record<string, unknown> }) => { must(await sb.from("news").update(payload(a.v)).eq("id", a.id)); await cover(a.id, a.v); }, "Сохранено");
  const publish = useAction(async (id: string) => must(await sb.from("news").update({ published_at: new Date().toISOString() }).eq("id", id)), "Опубликовано, уведомление ушло");
  const del = useAction(async (id: string) => must(await sb.from("news").delete().eq("id", id)), "Удалено");
  const send = useAction((v: Record<string, unknown>) => rpc("broadcast", {
    p_title: String(v.title), p_body: String(v.body), p_title_ky: toStr(v.title_ky), p_body_ky: toStr(v.body_ky), p_user: null, p_data: {},
  }), "Рассылка отправлена всем");

  return (
    <>
      {form.node}
      <Header title="Новости и рассылки" actions={canEdit && <>
        <Button onClick={() => form.open({ title: "Уведомление всем", submit: "Отправить всем", fields: [
          { name: "title", label: "Заголовок (рус.)", required: true }, { name: "body", label: "Текст (рус.)", type: "textarea", required: true },
          { name: "title_ky", label: "Заголовок (кырг.)" }, { name: "body_ky", label: "Текст (кырг.)", type: "textarea" },
        ], onSubmit: (v) => confirm("Отправить push всем пользователям?") ? send.mutateAsync(v) : Promise.reject() })}>Рассылка</Button>
        <Button tone="primary" onClick={() => form.open({ title: "Новость", fields, wide: true, initial: { published_at: toLocalInput(new Date().toISOString()) }, onSubmit: (v) => create.mutateAsync(v) })}>+ Новость</Button>
      </>} />
      {q.isLoading ? <Loading /> : !q.data?.length ? <Empty>Новостей нет</Empty> : (
        <div className="list">{q.data.map((n) => {
          const state = !n.published_at ? ["mute", "Черновик"] : new Date(n.published_at) > new Date() ? ["warn", `Выйдет ${dt(n.published_at)}`] : ["ok", `Опубликовано ${dt(n.published_at)}`];
          return (
            <Card key={n.id} title={<>{n.title} <Pill tone={state[0] as "ok"}>{state[1]}</Pill></>} actions={canEdit && <>
              {!n.published_at && <Button small tone="ok" onClick={() => publish.mutate(n.id)}>Опубликовать</Button>}
              <Button small onClick={() => form.open({ title: "Изменить новость", fields, wide: true, initial: { ...n, published_at: toLocalInput(n.published_at) }, onSubmit: (v) => edit.mutateAsync({ id: n.id, v }) })}>Изменить</Button>
              <Button small tone="bad" onClick={() => confirm("Удалить новость?") && del.mutate(n.id)}>Удалить</Button>
            </>}>
              {n.cover_path && <img className="cover" src={publicUrl(n.cover_path)!} alt="" />}
              <p className="story">{n.text}</p>
            </Card>
          );
        })}</div>
      )}
    </>
  );
}
