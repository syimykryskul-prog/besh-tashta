import { sb } from "./supabase";
import type { Attachment } from "./types";

export type AttachTo =
  | { fundraiser_id: string } | { report_id: string } | { expense_id: string } | { lot_id: string }
  | { news_id: string } | { application_id: string } | { donation_id: string } | { item_offer_id: string };

const kindOf = (mime: string): Attachment["kind"] =>
  mime.startsWith("image/") ? "photo" : mime.startsWith("video/") ? "video" : "doc";

/** Загрузить файлы в хранилище и записать их во «вложения». */
export async function uploadFiles(files: File[], bucket: "public" | "private", folder: string, to: AttachTo) {
  const out: string[] = [];
  for (const f of files) {
    const ext = f.name.includes(".") ? f.name.split(".").pop()!.toLowerCase() : "bin";
    const path = `${folder}/${crypto.randomUUID()}.${ext}`;
    const up = await sb.storage.from(bucket).upload(path, f, { contentType: f.type, upsert: false });
    if (up.error) throw up.error;
    const ins = await sb.from("attachments").insert({ kind: kindOf(f.type), bucket, path, mime: f.type, size: f.size, ...to });
    if (ins.error) throw ins.error;
    out.push(path);
  }
  return out;
}

/** Ссылка на файл: публичная или временная (1 час) для личных. */
export async function fileUrl(bucket: string, path: string): Promise<string> {
  if (bucket === "public") return sb.storage.from("public").getPublicUrl(path).data.publicUrl;
  const { data, error } = await sb.storage.from(bucket).createSignedUrl(path, 3600);
  if (error) throw error;
  return data.signedUrl;
}

export const publicUrl = (path: string | null) => (path ? sb.storage.from("public").getPublicUrl(path).data.publicUrl : null);
