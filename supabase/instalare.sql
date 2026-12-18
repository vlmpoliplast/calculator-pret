-- Calculator preț: baza de date. Se rulează o singură dată în Supabase → SQL Editor → New query → Run.

-- Toate datele calculatorului (materiale, accesorii, produse, setări) ca documente JSON.
create table if not exists public.docs (
  collection text not null,
  id         text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid(),
  primary key (collection, id)
);

-- Cine are acces și cu ce rol: viewer (doar vede), editor (modifică), admin.
create table if not exists public.members (
  user_id uuid primary key references auth.users on delete cascade,
  email   text,
  role    text not null default 'editor' check (role in ('viewer','editor','admin'))
);

-- Fiecare utilizator invitat („Invite user”) devine automat membru cu rol de editor. Conturile neinvitate nu primesc acces.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.invited_at is null then return new; end if;
  insert into public.members(user_id, email, role) values (new.id, new.email, 'editor')
  on conflict (user_id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Utilizatorii creați înainte de acest script.
insert into public.members(user_id, email, role)
  select id, email, 'editor' from auth.users on conflict (user_id) do nothing;

create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select role from public.members where user_id = auth.uid()
$$;

-- Permisiuni pentru API (accesul real e controlat de regulile RLS de mai jos).
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.docs to authenticated;
grant select on public.members to authenticated;
revoke all on public.docs from anon;
revoke all on public.members from anon;
grant execute on function public.my_role() to authenticated;

alter table public.docs enable row level security;
alter table public.members enable row level security;

drop policy if exists "membrii citesc" on public.docs;
drop policy if exists "editorii adaugă" on public.docs;
drop policy if exists "editorii modifică" on public.docs;
drop policy if exists "editorii șterg" on public.docs;
drop policy if exists "fiecare își vede rolul" on public.members;

create policy "membrii citesc"    on public.docs for select to authenticated using (public.my_role() is not null);
create policy "editorii adaugă"   on public.docs for insert to authenticated with check (public.my_role() in ('editor','admin'));
create policy "editorii modifică" on public.docs for update to authenticated using (public.my_role() in ('editor','admin')) with check (public.my_role() in ('editor','admin'));
create policy "editorii șterg"    on public.docs for delete to authenticated using (public.my_role() in ('editor','admin'));
create policy "fiecare își vede rolul" on public.members for select to authenticated using (user_id = auth.uid());

-- updated_by / updated_at: cine și când a modificat ultima dată.
create or replace function public.docs_set_updated() returns trigger
language plpgsql as $$
begin
  new.updated_by := auth.uid();
  new.updated_at := now();
  return new;
end $$;
drop trigger if exists docs_set_updated_trg on public.docs;
create trigger docs_set_updated_trg before insert or update on public.docs
  for each row execute function public.docs_set_updated();

-- Semn de activitate apelat zilnic din GitHub, ca proiectul gratuit să nu fie pus pe pauză. Nu întoarce date.
create or replace function public.ping() returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.docs)
$$;
revoke all on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;

-- Actualizări în timp real între colegi.
alter table public.docs replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;

-- Date de pornire: materiale și accesorii de exemplu (prețuri de înlocuit), un produs exemplu.
-- Nu suprascrie ce există deja.
insert into public.docs(collection,id,data) values
  ('accessories','ex-banda-perm','{"example": true, "name": "Bandă adezivă permanentă", "note": "", "price": 0.12, "unit": "m"}'::jsonb),
  ('accessories','ex-banda-resig','{"example": true, "name": "Bandă adezivă resigilabilă", "note": "", "price": 0.18, "unit": "m"}'::jsonb),
  ('accessories','ex-gaura-euro','{"example": true, "name": "Gaură euro / sombrero", "note": "", "price": 0.002, "unit": "buc"}'::jsonb),
  ('accessories','ex-gauri-aerisire','{"example": true, "name": "Găuri aerisire", "note": "", "price": 0.001, "unit": "buc"}'::jsonb),
  ('accessories','ex-macroperf','{"example": true, "name": "Macroperforare", "note": "", "price": 0.03, "unit": "m2"}'::jsonb),
  ('accessories','ex-microperf','{"example": true, "name": "Microperforare", "note": "", "price": 0.05, "unit": "m2"}'::jsonb),
  ('accessories','ex-ziplock','{"example": true, "name": "Ziplock", "note": "", "price": 0.35, "unit": "m"}'::jsonb),
  ('materials','ex-adeziv','{"density": 1.1, "example": true, "name": "Adeziv laminare", "note": "", "price": 22, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-alu','{"density": 2.71, "example": true, "name": "Folie aluminiu", "note": "", "price": 28, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-bopp','{"density": 0.91, "example": true, "name": "BOPP", "note": "", "price": 9.5, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-hdpe','{"density": 0.95, "example": true, "name": "HDPE", "note": "", "price": 7.2, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-ldpe','{"density": 0.92, "example": true, "name": "LDPE", "note": "", "price": 7.5, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-lldpe','{"density": 0.918, "example": true, "name": "LLDPE", "note": "", "price": 7.8, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-pa','{"density": 1.14, "example": true, "name": "PA (poliamidă)", "note": "", "price": 18, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-pet','{"density": 1.39, "example": true, "name": "PET", "note": "", "price": 10.5, "priceUnit": "kg"}'::jsonb),
  ('products','ex-pet-pe','{"layers": [{"id": "a1", "materialId": "ex-pet", "thickness": 12}, {"id": "a2", "materialId": "ex-adeziv", "thickness": 3}, {"id": "a3", "materialId": "ex-ldpe", "thickness": 50}], "lengthM": 2000, "markupPct": 20, "name": "Exemplu: PET 12 / PE 50 laminat", "notes": "Produs de exemplu, îl puteți șterge.", "processingPerKg": 2.5, "processingPerM2": 0, "updatedAt": "2026-11-27T10:00:00Z", "wastePct": 6, "widthMm": 1000}'::jsonb),
  ('settings','general','{"currency": "EUR"}'::jsonb)
on conflict (collection,id) do nothing;
