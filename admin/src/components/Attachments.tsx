import { useEffect, useState } from "react";
import { sb } from "../lib/supabase";
import { fileUrl } from "../lib/storage";
import type { Attachment } from "../lib/types";
import { useData } from "../lib/api";

type Ref = { col: "application_id" | "fundraiser_id" | "report_id" | "expense_id" | "donation_id" | "item_offer_id" | "volunteer_claim_id" | "lot_id" | "news_id"; id: string };

/** Фото, видео и документы записи. Личные файлы — по временной ссылке. */
export function Attachments({ of, compact }: { of: Ref; compact?: boolean }) {
  const q = useData(["att", of.col, of.id], async () => {
    const { data, error } = await sb.from("attachments").select("*").eq(of.col, of.id).order("created_at");
    if (error) throw error;
    return data as Attachment[];
  });
  if (!q.data?.length) return compact ? null : <small className="mute">Вложений нет</small>;
  return <div className="att">{q.data.map((a) => <Tile key={a.id} a={a} />)}</div>;
}

function Tile({ a }: { a: Attachment }) {
  const [url, setUrl] = useState<string | null>(null);
  useEffect(() => { fileUrl(a.bucket, a.path).then(setUrl).catch(() => setUrl(null)); }, [a.bucket, a.path]);
  if (!url) return <div className="tile">…</div>;
  if (a.kind === "photo") return <a className="tile" href={url} target="_blank" rel="noreferrer"><img src={url} alt="" loading="lazy" /></a>;
  if (a.kind === "video") return <a className="tile vid" href={url} target="_blank" rel="noreferrer">▶ Видео</a>;
  return <a className="tile doc" href={url} target="_blank" rel="noreferrer">Документ</a>;
}

export function AttachmentCount({ col, id }: Ref) {
  const q = useData(["attn", col, id], async () => {
    const { count } = await sb.from("attachments").select("id", { count: "exact", head: true }).eq(col, id);
    return count ?? 0;
  });
  return q.data ? <span className="mute">· {q.data} влож.</span> : null;
}
