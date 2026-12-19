// Типы строк БД (совпадают с supabase/migrations). Можно заменить
// сгенерированными: supabase gen types typescript --local > src/lib/db.ts
export type StaffRole = "owner" | "editor" | "viewer";
export type Gender = "male" | "female" | "company";
export type MemberStatus = "krasavchik" | "seitek" | "semetei" | "manas";
export type Category = "treatment" | "housing" | "food" | "study";
export type FundStatus = "active" | "closed" | "removed";
export type ReviewStatus = "pending" | "approved" | "rejected" | "need_info";
export type IncomeMethod = "elqr" | "receipt" | "items" | "auction" | "monthly" | "cash";
export type ExpenseKind = "payout" | "purchase" | "transport" | "rent" | "salary" | "bank_fee" | "other";
export type ItemKind = "clothes" | "shoes" | "food" | "medicine" | "school" | "furniture" | "tech" | "other";
export type LotStatus = "active" | "ended" | "paid" | "unpaid" | "cancelled";

export type Me = {
  id: string; phone: string; name: string; display_name: string; staff_role: StaffRole | null;
  blocked: boolean; lang: "ru" | "ky";
};

export type Profile = {
  id: string; phone: string | null; name: string; nickname: string | null; city: string; gender: Gender;
  about: string; avatar_path: string | null; inn: string | null; contact_person: string | null;
  is_donor: boolean; is_volunteer: boolean; is_needy: boolean; show_name: boolean; lang: "ru" | "ky";
  total_donated: number; volunteer_projects: number; nan_spent: number; warnings: number;
  blocked: boolean; blocked_at: string | null; blocked_reason: string | null; created_at: string;
  staff?: { role: StaffRole } | null;
};

export type Fundraiser = {
  id: string; title: string; title_ky: string | null; city: string; category: Category;
  story: string; story_ky: string | null; goal: number; urgent: boolean; cover_path: string | null;
  lat: number | null; lng: number | null; beneficiary_id: string | null; application_id: string | null;
  collected: number; donors_count: number; paid_out: number; complaints_count: number; under_review: boolean;
  status: FundStatus; close_reason: "goal_reached" | "admin" | null; closed_at: string | null;
  removed_reason: "admin" | "complaints" | null; removed_at: string | null; moved_to_fund: number;
  progress: number; created_at: string;
};

export type BudgetLine = { id: string; fundraiser_id: string; title: string; title_ky: string | null; amount: number; position: number };

export type Application = {
  id: string; user_id: string; full_name: string; age: number | null; city: string; category: Category;
  story: string; goal: number; contact_phone: string; status: ReviewStatus; admin_note: string;
  fundraiser_id: string | null; created_at: string; reviewed_at: string | null;
  profiles?: { name: string; phone: string | null } | null;
};

export type PayoutDetails = {
  id: string; fundraiser_id: string; bank: string; account: string; holder_name: string; note: string;
  status: ReviewStatus; admin_note: string; created_at: string; fundraisers?: { title: string } | null;
};

export type Donation = {
  id: string; user_id: string | null; donor_label: string; fundraiser_id: string | null; amount: number;
  method: IncomeMethod; status: "pending" | "confirmed" | "rejected"; anonymous: boolean;
  bank_name: string; paid_on: string | null; note: string; admin_note: string;
  confirmed_at: string | null; created_at: string; fundraisers?: { title: string } | null;
};

export type Expense = {
  id: string; kind: ExpenseKind; amount: number; note: string; fundraiser_id: string | null;
  spent_at: string; created_by: string | null; created_at: string;
};

export type ItemOffer = {
  id: string; user_id: string; kind: ItemKind; description: string; condition: "new" | "used";
  delivery: "drop_off" | "pickup"; address: string; fundraiser_id: string | null;
  state: "pending" | "accepted" | "delivered" | "rejected"; value: number; admin_note: string; created_at: string;
  profiles?: { name: string; phone: string | null } | null; fundraisers?: { title: string } | null;
};

export type ServiceOffer = {
  id: string; user_id: string; skill: "doctor" | "lawyer" | "tutor" | "driver" | "other"; text: string;
  hours: number; status: ReviewStatus; admin_note: string; created_at: string;
  profiles?: { name: string; phone: string | null } | null;
};

export type VolunteerClaim = {
  id: string; user_id: string; fundraiser_id: string | null; project: string; happened_on: string;
  note: string; status: ReviewStatus; admin_note: string; created_at: string;
  profiles?: { name: string; phone: string | null; volunteer_projects: number } | null;
};

export type Complaint = {
  id: string; fundraiser_id: string; user_id: string; reason: "fraud" | "false_info" | "already_helped" | "other";
  comment: string; resolved: boolean; created_at: string; profiles?: { name: string } | null;
};

export type Lot = {
  id: string; title: string; title_ky: string | null; owner_name: string; owner_name_ky: string | null;
  story: string; story_ky: string | null; cover_path: string | null; start_price: number; step: number;
  starts_at: string; ends_at: string; fundraiser_id: string | null; status: LotStatus;
  current_price: number | null; bids_count: number; leader_id: string | null; closed_early: boolean;
  ended_at: string | null; winner_id: string | null; final_price: number | null; pay_deadline: string | null; paid_at: string | null;
  created_at: string;
};

export type News = {
  id: string; title: string; title_ky: string | null; text: string; text_ky: string | null;
  cover_path: string | null; published_at: string | null; notified: boolean; created_at: string;
};

export type Partner = {
  id: string; name: string; kind: string; kind_ky: string | null; offer: string; offer_ky: string | null;
  cost: number; logo_path: string | null; address: string; active: boolean; position: number;
};

export type DropPoint = {
  id: string; name: string; city: string; address: string; hours: string;
  lat: number | null; lng: number | null; active: boolean;
};

export type Attachment = {
  id: string; kind: "photo" | "video" | "doc"; bucket: "public" | "private"; path: string; mime: string;
  size: number; created_at: string;
};

export type ReportRow = {
  id: string; op: "in" | "out"; at: string; day: string; title: string; method: string; amount: number;
  fundraiser_id: string | null; fundraiser_title: string | null; note: string; by_name: string | null;
};

export type Setting = { key: string; value: unknown; description: string; updated_at: string };

export type AuditRow = {
  id: number; actor: string | null; action: string; entity: string; entity_id: string | null;
  diff: Record<string, unknown>; created_at: string;
};

export type QueueCounts = {
  applications: number; payout_details: number; receipts: number; volunteers: number;
  items: number; services: number; complaints: number; unpaid_lots: number;
};
