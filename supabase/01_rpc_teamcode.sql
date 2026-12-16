-- Schritt 1a (additiv, alte App läuft weiter): Lesen/Schreiben über Funktionen mit Teamcode
create extension if not exists pgcrypto with schema extensions;

create or replace function public.get_game(p_id text)
returns table(state jsonb, version integer)
language sql stable security definer set search_path = public as $$
  select g.state, g.version from public.games g where g.id = p_id;
$$;

create or replace function public.game_exists(p_id text)
returns boolean language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.games where id = p_id);
$$;

create or replace function public.create_game(p_id text, p_state jsonb)
returns integer language plpgsql security definer set search_path = public as $$
begin
  if p_id !~ '^[a-z0-9-]{4,30}$' then raise exception 'bad team id'; end if;
  if pg_column_size(p_state) > 200000 then raise exception 'state too large'; end if;
  insert into public.games(id, state, version, updated_at) values (p_id, p_state, 0, now())
  on conflict (id) do nothing;
  return 0;
end; $$;

create or replace function public.save_game(p_id text, p_state jsonb, p_version integer)
returns integer language plpgsql security definer set search_path = public as $$
declare v integer;
begin
  if pg_column_size(p_state) > 200000 then return -1; end if;
  update public.games set state = p_state, version = version + 1, updated_at = now()
   where id = p_id and version = p_version
   returning version into v;
  return coalesce(v, -1);
end; $$;

create or replace function public.get_team_photo(p_id text)
returns text language sql stable security definer set search_path = public as $$
  select data from public.team_photos where id = p_id;
$$;

create or replace function public.save_team_photo(p_id text, p_data text)
returns boolean language plpgsql security definer set search_path = public as $$
begin
  if p_data not like 'data:image/jpeg;base64,%' or length(p_data) > 600000 then return false; end if;
  if not exists(select 1 from public.games where id = p_id) then return false; end if;
  insert into public.team_photos(id, data, updated_at) values (p_id, p_data, now())
  on conflict (id) do update set data = excluded.data, updated_at = now();
  return true;
end; $$;

-- Spielleitungs-PIN liegt nur noch gehasht in der Datenbank, nicht mehr im Quelltext
create table if not exists public.app_secrets (key text primary key, value text not null);
alter table public.app_secrets enable row level security;
revoke all on public.app_secrets from anon, authenticated;

create or replace function public.check_admin(p_pin text)
returns boolean language sql stable security definer set search_path = public, extensions as $$
  select exists(select 1 from public.app_secrets where key = 'admin_pin' and value = extensions.crypt(p_pin, value));
$$;

revoke all on function public.get_game(text), public.game_exists(text), public.create_game(text, jsonb),
  public.save_game(text, jsonb, integer), public.get_team_photo(text), public.save_team_photo(text, text), public.check_admin(text) from public;
grant execute on function public.get_game(text), public.game_exists(text), public.create_game(text, jsonb),
  public.save_game(text, jsonb, integer), public.get_team_photo(text), public.save_team_photo(text, text), public.check_admin(text) to anon, authenticated;
