-- Demonio cloud integration. Run AFTER the original three-table setup.
-- Safe to run again; existing player profiles and scores are preserved.
begin;

-- Keep player rows private. Only the RPCs below may write them.
alter table public.players enable row level security;
alter table public.player_progress enable row level security;
alter table public.levels enable row level security;
revoke all on public.players, public.player_progress, public.levels from public, anon, authenticated;
grant select on public.players, public.player_progress, public.levels to authenticated;

-- Idempotency receipts: a retried completion must not double-count deaths.
create table if not exists public.demonio_completion_receipts (
  player_id uuid not null references public.players(player_id) on delete cascade,
  run_id uuid not null,
  level_id integer not null references public.levels(level_id),
  created_at timestamptz not null default now(),
  primary key (player_id, run_id)
);
alter table public.demonio_completion_receipts enable row level security;
revoke all on public.demonio_completion_receipts from public, anon, authenticated;

-- Return only the signed-in player's state; never expose email or tokens.
create or replace function public.demonio_my_profile()
returns jsonb language sql volatile security invoker set search_path = '' as $$
  select jsonb_build_object(
    'name', p.username,
    'unlocked', p.unlocked_level,
    'scores', coalesce((select jsonb_object_agg(s.level_id::text, s.best_score)
      from public.player_progress s where s.player_id = p.player_id and s.is_completed), '{}'::jsonb)
  ) from public.players p where p.player_id = auth.uid();
$$;

create or replace function public.demonio_ensure_profile(p_username text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  display_name text;
begin
  if uid is null then raise exception 'Authentication required'; end if;
  -- The signup metadata provides a fallback after email confirmation.
  select nullif(btrim(raw_user_meta_data->>'username'), '') into display_name
    from auth.users where id = uid;
  display_name := coalesce(display_name, nullif(btrim(p_username), ''));
  if not exists (select 1 from public.players where player_id = uid) then
    if display_name is null or char_length(display_name) not between 1 and 24 then
      raise exception 'Enter a player name of 1 to 24 characters';
    end if;
    insert into public.players(player_id, username) values (uid, display_name)
      on conflict (player_id) do nothing;
  end if;
  return public.demonio_my_profile();
end;
$$;

create or replace function public.demonio_record_completion(
  p_run_id uuid, p_level_id integer, p_deaths integer, p_seconds double precision
)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  unlocked integer;
  new_score integer;
  inserted_count integer;
begin
  if uid is null then raise exception 'Authentication required'; end if;
  if p_run_id is null or p_level_id is null or p_level_id not between 1 and 12
    or p_deaths is null or p_deaths not between 0 and 1000000
    or p_seconds is null or not (p_seconds between 0 and 604800)
  then raise exception 'Invalid completion data'; end if;
  select unlocked_level into unlocked from public.players where player_id = uid for update;
  if not found then raise exception 'Create a player profile first'; end if;
  if exists (select 1 from public.demonio_completion_receipts where player_id = uid and run_id = p_run_id) then
    return public.demonio_my_profile();
  end if;
  if p_level_id > unlocked then raise exception 'Complete earlier levels first'; end if;
  new_score := greatest(100, 1000 - p_deaths * 50 - floor(p_seconds)::integer * 2);
  insert into public.demonio_completion_receipts(player_id, run_id, level_id)
    values (uid, p_run_id, p_level_id) on conflict do nothing;
  get diagnostics inserted_count = row_count;
  if inserted_count = 0 then return public.demonio_my_profile(); end if;
  insert into public.player_progress(player_id, level_id, is_completed, best_score, best_time, total_deaths)
    values (uid, p_level_id, true, new_score, p_seconds, p_deaths)
    on conflict (player_id, level_id) do update set
      is_completed = true,
      best_score = greatest(public.player_progress.best_score, excluded.best_score),
      best_time = least(public.player_progress.best_time, excluded.best_time),
      total_deaths = least(2147483647::bigint, public.player_progress.total_deaths::bigint + excluded.total_deaths)::integer,
      updated_at = now();
  update public.players set unlocked_level = greatest(unlocked_level, least(p_level_id + 1, 12))
    where player_id = uid;
  return public.demonio_my_profile();
end;
$$;

-- Expose display name and aggregate score only, not personal account data.
create or replace function public.demonio_leaderboard()
returns table(name text, score bigint) language sql stable security definer set search_path = '' as $$
  select p.username::text, coalesce(sum(s.best_score), 0)::bigint
  from public.players p
  left join public.player_progress s on s.player_id = p.player_id and s.is_completed
  where auth.uid() is not null
  group by p.player_id, p.username
  order by 2 desc, lower(p.username), p.player_id
  limit 100;
$$;

revoke all on function public.demonio_my_profile() from public, anon, authenticated;
revoke all on function public.demonio_ensure_profile(text) from public, anon, authenticated;
revoke all on function public.demonio_record_completion(uuid, integer, integer, double precision) from public, anon, authenticated;
revoke all on function public.demonio_leaderboard() from public, anon, authenticated;
grant execute on function public.demonio_my_profile() to authenticated;
grant execute on function public.demonio_ensure_profile(text) to authenticated;
grant execute on function public.demonio_record_completion(uuid, integer, integer, double precision) to authenticated;
grant execute on function public.demonio_leaderboard() to authenticated;
commit;
