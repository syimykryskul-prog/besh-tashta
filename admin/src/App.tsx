import { Navigate, Route, Routes } from "react-router-dom";
import { useAuth } from "./lib/auth";
import { Layout } from "./components/Layout";
import { Loading } from "./components/ui";
import { Login } from "./pages/Login";
import { Dashboard } from "./pages/Dashboard";
import { Review } from "./pages/Review";
import { Fundraisers } from "./pages/Fundraisers";
import { FundraiserEdit } from "./pages/FundraiserEdit";
import { Finance } from "./pages/Finance";
import { Users } from "./pages/Users";
import { Complaints } from "./pages/Complaints";
import { Auction } from "./pages/Auction";
import { News } from "./pages/News";
import { Partners } from "./pages/Partners";
import { Staff } from "./pages/Staff";
import { Settings } from "./pages/Settings";
import { Audit } from "./pages/Audit";

export function App() {
  const { session, me, loading } = useAuth();
  if (loading) return <Loading />;
  // В кабинет — только сотрудники. Права всё равно проверяет сервер.
  if (!session || !me?.staff_role) return <Login />;
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route index element={<Dashboard />} />
        <Route path="review" element={<Review />} />
        <Route path="fundraisers" element={<Fundraisers />} />
        <Route path="fundraisers/:id" element={<FundraiserEdit />} />
        <Route path="finance" element={<Finance />} />
        <Route path="users" element={<Users />} />
        <Route path="complaints" element={<Complaints />} />
        <Route path="auction" element={<Auction />} />
        <Route path="news" element={<News />} />
        <Route path="partners" element={<Partners />} />
        <Route path="staff" element={<Staff />} />
        <Route path="settings" element={<Settings />} />
        <Route path="audit" element={<Audit />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Route>
    </Routes>
  );
}
