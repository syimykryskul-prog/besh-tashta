import { createContext, useContext, useEffect, useState, type ReactNode } from "react";
import type { Session } from "@supabase/supabase-js";
import { sb } from "./supabase";
import type { Me } from "./types";

type Auth = {
  session: Session | null;
  me: Me | null;
  loading: boolean;
  canEdit: boolean;
  isOwner: boolean;
  reload: () => Promise<void>;
  signOut: () => Promise<void>;
};

const Ctx = createContext<Auth>(null as unknown as Auth);
export const useAuth = () => useContext(Ctx);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null);
  const [me, setMe] = useState<Me | null>(null);
  const [loading, setLoading] = useState(true);

  async function load(s: Session | null) {
    setSession(s);
    if (!s) { setMe(null); setLoading(false); return; }
    const { data } = await sb.rpc("me");
    setMe((data as Me) ?? null);
    setLoading(false);
  }

  useEffect(() => {
    sb.auth.getSession().then(({ data }) => load(data.session));
    const { data } = sb.auth.onAuthStateChange((_e, s) => { void load(s); });
    return () => data.subscription.unsubscribe();
  }, []);

  const role = me?.staff_role ?? null;
  return (
    <Ctx.Provider value={{
      session, me, loading,
      canEdit: role === "owner" || role === "editor",
      isOwner: role === "owner",
      reload: async () => load((await sb.auth.getSession()).data.session),
      signOut: async () => { await sb.auth.signOut(); },
    }}>
      {children}
    </Ctx.Provider>
  );
}
