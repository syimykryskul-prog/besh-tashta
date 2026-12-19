import { createContext, useContext, useEffect, useRef, useState, type ReactNode } from "react";

/* ---------- уведомления ---------- */
type Toast = (text: string, tone?: "ok" | "bad") => void;
const ToastCtx = createContext<Toast>(() => {});
export const useToast = () => useContext(ToastCtx);

export function ToastProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<{ id: number; text: string; tone: string }[]>([]);
  const toast: Toast = (text, tone = "ok") => {
    const id = Date.now() + Math.random();
    setItems((x) => [...x, { id, text, tone }]);
    setTimeout(() => setItems((x) => x.filter((i) => i.id !== id)), 3500);
  };
  return (
    <ToastCtx.Provider value={toast}>
      {children}
      <div className="toasts" role="status" aria-live="polite">
        {items.map((i) => <div key={i.id} className={`toast ${i.tone}`}>{i.text}</div>)}
      </div>
    </ToastCtx.Provider>
  );
}

/* ---------- простые блоки ---------- */
type BtnProps = React.ButtonHTMLAttributes<HTMLButtonElement> & { tone?: "primary" | "ok" | "bad" | "ghost"; small?: boolean };
export function Button({ tone = "ghost", small, className = "", ...p }: BtnProps) {
  return <button {...p} className={`btn ${tone} ${small ? "sm" : ""} ${className}`} />;
}

export const Pill = ({ tone = "info", children }: { tone?: "info" | "ok" | "warn" | "bad" | "mute"; children: ReactNode }) =>
  <span className={`pill ${tone}`}>{children}</span>;

export const Card = ({ title, actions, children, className = "" }: { title?: ReactNode; actions?: ReactNode; children: ReactNode; className?: string }) => (
  <section className={`card ${className}`}>
    {(title || actions) && <div className="card-h"><h3>{title}</h3><div className="row">{actions}</div></div>}
    {children}
  </section>
);

export const Stat = ({ label, value, sub, hero }: { label: string; value: ReactNode; sub?: ReactNode; hero?: boolean }) => (
  <div className={`card stat ${hero ? "hero" : ""}`}><small>{label}</small><b>{value}</b>{sub && <span>{sub}</span>}</div>
);

export const Empty = ({ children = "Пусто" }: { children?: ReactNode }) => <div className="empty">{children}</div>;
export const Loading = () => <div className="empty">Загрузка…</div>;
export const ErrorBox = ({ error }: { error: unknown }) =>
  <div className="banner bad">{(error as { message?: string })?.message ?? String(error)}</div>;

export function Header({ title, sub, actions }: { title: string; sub?: ReactNode; actions?: ReactNode }) {
  return (
    <div className="hd">
      <div><h1>{title}</h1>{sub && <p>{sub}</p>}</div>
      <div className="row">{actions}</div>
    </div>
  );
}

export function Tabs<T extends string>({ value, onChange, items }: {
  value: T; onChange: (v: T) => void; items: { value: T; label: string; count?: number }[];
}) {
  return (
    <div className="tabs" role="tablist">
      {items.map((i) => (
        <button key={i.value} role="tab" aria-selected={i.value === value} onClick={() => onChange(i.value)}>
          {i.label}{i.count ? <span className="cnt">{i.count}</span> : null}
        </button>
      ))}
    </div>
  );
}

export function Progress({ value, goal }: { value: number; goal: number }) {
  const p = goal ? Math.min(100, (value / goal) * 100) : 0;
  return <div className="bar" aria-label={`${Math.round(p)}%`}><i className={p >= 100 ? "full" : ""} style={{ width: `${p}%` }} /></div>;
}

/* ---------- модальное окно ---------- */
export function Modal({ title, onClose, children, wide }: { title: string; onClose: () => void; children: ReactNode; wide?: boolean }) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => { ref.current?.showModal(); }, []);
  return (
    <dialog ref={ref} className={`modal ${wide ? "wide" : ""}`} onClose={onClose} onCancel={onClose}>
      <div className="modal-h"><h2>{title}</h2><button className="x" aria-label="Закрыть" onClick={onClose}>×</button></div>
      {children}
    </dialog>
  );
}

/* ---------- форма по описанию полей ---------- */
export type Field = {
  name: string;
  label: string;
  type?: "text" | "textarea" | "number" | "select" | "checkbox" | "datetime" | "date" | "files";
  options?: { value: string; label: string }[];
  required?: boolean;
  placeholder?: string;
  hint?: string;
  min?: number;
  accept?: string;
  half?: boolean;
};
export type Values = Record<string, unknown>;

export function FormModal({ title, fields, initial = {}, submit = "Сохранить", onSubmit, onClose, tone = "primary", wide }: {
  title: string; fields: Field[]; initial?: Values; submit?: string; tone?: BtnProps["tone"]; wide?: boolean;
  onSubmit: (v: Values) => Promise<unknown>; onClose: () => void;
}) {
  const [v, setV] = useState<Values>(() => {
    const o: Values = {};
    for (const f of fields) o[f.name] = initial[f.name] ?? (f.type === "checkbox" ? false : f.type === "files" ? [] : "");
    return o;
  });
  const [busy, setBusy] = useState(false);
  const set = (k: string, x: unknown) => setV((o) => ({ ...o, [k]: x }));

  return (
    <Modal title={title} onClose={onClose} wide={wide}>
      <form className="form" onSubmit={async (e) => {
        e.preventDefault();
        setBusy(true);
        try { await onSubmit(v); onClose(); } catch { /* ошибку показал useAction */ } finally { setBusy(false); }
      }}>
        {fields.map((f) => (
          <label key={f.name} className={`f ${f.type === "checkbox" ? "chk" : ""} ${f.half ? "half" : ""}`}>
            {f.type !== "checkbox" && <span>{f.label}{f.required && " *"}</span>}
            {f.type === "textarea" ? (
              <textarea value={String(v[f.name] ?? "")} required={f.required} placeholder={f.placeholder} onChange={(e) => set(f.name, e.target.value)} />
            ) : f.type === "select" ? (
              <select value={String(v[f.name] ?? "")} required={f.required} onChange={(e) => set(f.name, e.target.value)}>
                {!f.required && <option value="">—</option>}
                {f.options?.map((o) => <option key={o.value} value={o.value}>{o.label}</option>)}
              </select>
            ) : f.type === "checkbox" ? (
              <><input type="checkbox" checked={Boolean(v[f.name])} onChange={(e) => set(f.name, e.target.checked)} />{f.label}</>
            ) : f.type === "files" ? (
              <input type="file" multiple accept={f.accept ?? "image/*,video/*,application/pdf"} onChange={(e) => set(f.name, [...(e.target.files ?? [])])} />
            ) : (
              <input
                type={f.type === "number" ? "number" : f.type === "datetime" ? "datetime-local" : f.type === "date" ? "date" : "text"}
                min={f.min} step={f.type === "number" ? 1 : undefined}
                value={String(v[f.name] ?? "")} required={f.required} placeholder={f.placeholder}
                onChange={(e) => set(f.name, e.target.value)} />
            )}
            {f.hint && <small className="hint">{f.hint}</small>}
          </label>
        ))}
        <div className="row end">
          <Button type="button" onClick={onClose}>Отмена</Button>
          <Button type="submit" tone={tone} disabled={busy}>{busy ? "…" : submit}</Button>
        </div>
      </form>
    </Modal>
  );
}

/** Вызвать форму из обработчика: const ask = useAsk(); ask({...}) */
export function useForm() {
  const [form, setForm] = useState<Parameters<typeof FormModal>[0] | null>(null);
  const open = (p: Omit<Parameters<typeof FormModal>[0], "onClose">) => setForm({ ...p, onClose: () => setForm(null) });
  return { open, node: form ? <FormModal {...form} /> : null };
}

export const toNum = (x: unknown) => (x === "" || x == null ? null : Number(x));
export const toStr = (x: unknown) => (x == null || x === "" ? null : String(x).trim());
