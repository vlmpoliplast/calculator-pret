-- Calculator preț: actualizare decembrie 2026. Se rulează o dată în Supabase → SQL Editor → New query → Run.
-- Se poate rula din nou fără probleme. Nu modifică datele (produse, materiale, oferte).

-- 1. Acces doar pentru cei invitați.
--    Până acum, ORICE cont nou devenea automat editor. Dacă înscrierea liberă era pornită
--    (Authentication → Sign In / Providers → Email → Allow new users to sign up), oricine își putea face cont.
--    De acum, rol primesc automat doar conturile create cu „Invite user”. Altfel, adminul îl adaugă în tabelul members.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.invited_at is null then return new; end if;
  insert into public.members(user_id, email, role) values (new.id, new.email, 'editor')
  on conflict (user_id) do nothing;
  return new;
end $$;

-- 2. updated_by / updated_at arată cine și când a modificat ultima dată (nu doar cine a creat).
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

-- 3. Semn de activitate: GitHub îl apelează zilnic (.github/workflows/supabase-activ.yml),
--    ca proiectul gratuit să nu fie pus pe pauză după 7 zile fără folosire. Nu întoarce date.
create or replace function public.ping() returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.docs)
$$;
revoke all on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;

-- 4. Verificare: cine are acces acum. Dacă vedeți un email necunoscut, ștergeți-l din
--    Authentication → Users (dispare automat și din members).
select m.email, m.role, u.invited_at is not null as invitat, u.created_at, u.last_sign_in_at
  from public.members m join auth.users u on u.id = m.user_id
 order by u.created_at;
