-- Dongba World · shared villagers
-- Paste this whole file into Supabase → SQL Editor → New query, then press Run.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.villagers (
  id         text primary key check (char_length(id) between 8 and 64),
  name       text not null check (char_length(name) between 1 and 24),
  face       text not null check (char_length(face) <= 70000),
  pinned     boolean not null default false,
  key_hash   text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.villagers enable row level security;

-- visitors may read names and faces, never the secret key hash
revoke all on public.villagers from anon, authenticated;
grant select (id, name, face, pinned, updated_at) on public.villagers to anon, authenticated;
drop policy if exists "anyone can read villagers" on public.villagers;
create policy "anyone can read villagers" on public.villagers for select using (true);

-- create or update your own villager (needs the secret key kept in your browser)
create or replace function public.dw_save_villager(p_id text, p_key text, p_name text, p_face text)
returns void language plpgsql security definer set search_path = public, extensions as $$
declare h text;
begin
  if char_length(coalesce(p_key, '')) < 16 then raise exception 'bad key'; end if;
  h := encode(extensions.digest(p_key, 'sha256'), 'hex');
  insert into public.villagers (id, name, face, key_hash)
  values (p_id, left(btrim(p_name), 24), p_face, h)
  on conflict (id) do update
    set name = excluded.name, face = excluded.face, updated_at = now()
    where public.villagers.key_hash = h;
end $$;

-- remove your own villager
create or replace function public.dw_remove_villager(p_id text, p_key text)
returns void language sql security definer set search_path = public, extensions as $$
  delete from public.villagers
  where id = p_id and key_hash = encode(extensions.digest(p_key, 'sha256'), 'hex');
$$;

revoke all on function public.dw_save_villager(text, text, text, text) from public;
revoke all on function public.dw_remove_villager(text, text) from public;
grant execute on function public.dw_save_villager(text, text, text, text) to anon, authenticated;
grant execute on function public.dw_remove_villager(text, text) to anon, authenticated;
