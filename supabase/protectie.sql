-- Calculator preț: protecție suplimentară. Se rulează o singură dată în Supabase → SQL Editor → New query → Run.
-- Se poate rula din nou fără probleme.

-- 1. Primul cont creat (proprietarul) devine administrator.
update public.members set role = 'admin'
 where user_id = (select id from auth.users order by created_at limit 1);

-- 2. Doar administratorul poate șterge definitiv. Colegii (editor) pot crea, modifica și arhiva.
drop policy if exists "editorii șterg" on public.docs;
drop policy if exists "adminii șterg" on public.docs;
create policy "adminii șterg" on public.docs for delete to authenticated using (public.my_role() = 'admin');

-- 3. Istoric automat: la fiecare modificare sau ștergere se păstrează varianta veche.
--    Modificările repetate la același produs se adună într-o singură copie la 10 minute; ștergerile se păstrează mereu.
create table if not exists public.docs_history (
  hist_id    bigint generated always as identity primary key,
  collection text not null,
  id         text not null,
  data       jsonb,
  op         text not null,
  changed_at timestamptz not null default now(),
  changed_by uuid default auth.uid()
);
create index if not exists docs_history_doc on public.docs_history (collection, id, changed_at desc);
alter table public.docs_history enable row level security;
revoke all on public.docs_history from anon;
grant select on public.docs_history to authenticated;
drop policy if exists "adminii citesc istoricul" on public.docs_history;
create policy "adminii citesc istoricul" on public.docs_history for select to authenticated using (public.my_role() = 'admin');

create or replace function public.docs_keep_history() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'UPDATE' and exists (
    select 1 from public.docs_history h
     where h.collection = old.collection and h.id = old.id and h.op = 'update'
       and h.changed_at > now() - interval '10 minutes') then
    return null;
  end if;
  insert into public.docs_history(collection, id, data, op) values (old.collection, old.id, old.data, lower(tg_op));
  return null;
end $$;
drop trigger if exists docs_history_trg on public.docs;
create trigger docs_history_trg after update or delete on public.docs
  for each row execute function public.docs_keep_history();

-- 4. Curățenie: copiile mai vechi de un an se șterg singure (la fiecare modificare, foarte rar costisitor).
create or replace function public.docs_history_cleanup() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if random() < 0.01 then delete from public.docs_history where changed_at < now() - interval '365 days'; end if;
  return null;
end $$;
drop trigger if exists docs_history_cleanup_trg on public.docs_history;
create trigger docs_history_cleanup_trg after insert on public.docs_history
  for each statement execute function public.docs_history_cleanup();
