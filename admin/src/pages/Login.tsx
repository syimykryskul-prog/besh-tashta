import { useState } from "react";
import { sb } from "../lib/supabase";
import { useAuth } from "../lib/auth";
import { errorText } from "../lib/api";
import { Button } from "../components/ui";

/** Вход по номеру телефона и коду из SMS. Пускаем только сотрудников. */
export function Login() {
  const { session, me, signOut } = useAuth();
  const [step, setStep] = useState<"phone" | "code">("phone");
  const [num, setNum] = useState("");
  const [code, setCode] = useState("");
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const full = `+996${num}`;

  if (session && me && !me.staff_role) {
    return (
      <div className="login"><div className="lbox">
        <h1>Нет доступа</h1>
        <p className="sub">Номер {me.phone ? `+${me.phone}` : ""} не добавлен в сотрудники фонда. Попросите владельца выдать доступ.</p>
        <Button onClick={signOut}>Войти с другим номером</Button>
      </div></div>
    );
  }

  return (
    <div className="login"><div className="lbox">
      <div className="logo"><img src="/logo_white.png" alt="" /><span>Беш Ташта</span></div>
      <h1>Кабинет фонда</h1>
      {step === "phone" ? (
        <form onSubmit={async (e) => {
          e.preventDefault();
          if (num.length !== 9) { setErr("Введите 9 цифр номера"); return; }
          setBusy(true); setErr("");
          const { error } = await sb.auth.signInWithOtp({ phone: full, options: { shouldCreateUser: false } });
          setBusy(false);
          if (error) setErr(error.message.includes("Signups not allowed") ? "Номер не зарегистрирован в приложении" : errorText(error));
          else setStep("code");
        }}>
          <p className="sub">Введите номер — пришлём код по SMS.</p>
          <div className="ph"><span>+996</span>
            <input inputMode="numeric" autoComplete="tel-national" autoFocus value={num} placeholder="700 000 001"
              onChange={(e) => setNum(e.target.value.replace(/\D/g, "").slice(0, 9))} aria-label="Номер телефона" />
          </div>
          <div className="err">{err}</div>
          <Button tone="primary" disabled={busy} className="wide">{busy ? "Отправляем…" : "Получить код"}</Button>
        </form>
      ) : (
        <form onSubmit={async (e) => {
          e.preventDefault();
          setBusy(true); setErr("");
          const { error } = await sb.auth.verifyOtp({ phone: full, token: code, type: "sms" });
          setBusy(false);
          if (error) setErr("Неверный или просроченный код");
        }}>
          <p className="sub">Код отправлен на {full.replace(/^\+996(\d{3})(\d{3})(\d{3})$/, "+996 $1 $2 $3")}</p>
          <input className="code" inputMode="numeric" autoComplete="one-time-code" autoFocus value={code}
            onChange={(e) => setCode(e.target.value.replace(/\D/g, "").slice(0, 6))} aria-label="Код из SMS" />
          <div className="err">{err}</div>
          <Button tone="primary" disabled={busy || code.length < 4} className="wide">{busy ? "Проверяем…" : "Войти"}</Button>
          <button type="button" className="link" onClick={() => { setStep("phone"); setCode(""); }}>Изменить номер</button>
        </form>
      )}
    </div></div>
  );
}
