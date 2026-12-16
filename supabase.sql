-- Schéma Supabase utilisé par Jetons (à coller dans le SQL Editor si besoin)
create table if not exists public.poker_tables (
  code text primary key check (code ~ '^[A-Z0-9]{4}$'),
  state jsonb not null,
  version int not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.poker_tables enable row level security;
drop policy if exists "poker read" on public.poker_tables;
create policy "poker read" on public.poker_tables for select to anon, authenticated using (true);

create or replace function public.poker_create(p_code text, p_state jsonb)
returns void language plpgsql security definer set search_path = public as $$
begin
  if octet_length(p_state::text) > 200000 then raise exception 'state too large'; end if;
  insert into poker_tables(code, state) values (upper(p_code), p_state);
exception when unique_violation then raise exception 'exists';
end $$;

create or replace function public.poker_save(p_code text, p_version int, p_state jsonb)
returns int language plpgsql security definer set search_path = public as $$
declare v int;
begin
  if octet_length(p_state::text) > 200000 then raise exception 'state too large'; end if;
  update poker_tables set state = p_state, version = version + 1, updated_at = now()
   where code = upper(p_code) and version = p_version
   returning version into v;
  if v is null then raise exception 'conflict'; end if;
  return v;
end $$;

revoke all on function public.poker_create(text, jsonb) from public;
revoke all on function public.poker_save(text, int, jsonb) from public;
grant execute on function public.poker_create(text, jsonb) to anon, authenticated;
grant execute on function public.poker_save(text, int, jsonb) to anon, authenticated;
alter table public.poker_tables replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.poker_tables;
exception when duplicate_object then null; end $$;

-- Ligue entre amis
create table if not exists public.poker_leagues (
  code text primary key check (code ~ '^[A-Z0-9]{5}$'),
  name text not null check (char_length(name) between 1 and 40),
  sessions jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.poker_leagues enable row level security;
drop policy if exists "league read" on public.poker_leagues;
create policy "league read" on public.poker_leagues for select to anon, authenticated using (true);
create or replace function public.poker_league_create(p_code text, p_name text)
returns void language plpgsql security definer set search_path = public as $$
begin
  insert into poker_leagues(code, name) values (upper(p_code), left(p_name, 40));
exception when unique_violation then raise exception 'exists';
end $$;
create or replace function public.poker_league_add(p_code text, p_session jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare cur jsonb;
begin
  if octet_length(p_session::text) > 20000 then raise exception 'too large'; end if;
  select sessions into cur from poker_leagues where code = upper(p_code) for update;
  if cur is null then raise exception 'not found'; end if;
  if jsonb_array_length(cur) >= 500 then raise exception 'league full'; end if;
  if exists (select 1 from jsonb_array_elements(cur) e where e->>'table' = p_session->>'table') then
    raise exception 'already';
  end if;
  update poker_leagues set sessions = cur || jsonb_build_array(p_session), updated_at = now() where code = upper(p_code);
end $$;
revoke all on function public.poker_league_create(text, text) from public;
revoke all on function public.poker_league_add(text, jsonb) from public;
grant execute on function public.poker_league_create(text, text) to anon, authenticated;
grant execute on function public.poker_league_add(text, jsonb) to anon, authenticated;
