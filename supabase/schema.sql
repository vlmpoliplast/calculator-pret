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
