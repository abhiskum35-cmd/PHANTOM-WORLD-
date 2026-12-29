-- PHANTOM WORLD: Supabase starter schema
-- Run this in Supabase SQL Editor after creating a project.
-- This schema prepares online profiles, match history, friendships and invites.
-- It does NOT connect the static GitHub Pages frontend automatically.

create extension if not exists pgcrypto;

create table if not exists public.player_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  username text not null check (char_length(username) between 2 and 18),
  avatar text not null default 'P' check (char_length(avatar) <= 8),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists player_profiles_username_lower_idx
  on public.player_profiles (lower(username));

create table if not exists public.match_history (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references auth.users(id) on delete cascade,
  game_key text not null check (game_key in ('tictactoe','snake','memory','reaction')),
  score integer not null default 0 check (score >= 0),
  outcome text not null default 'played' check (outcome in ('win','loss','draw','played')),
  played_at timestamptz not null default now()
);
create index if not exists match_history_player_date_idx
  on public.match_history (player_id, played_at desc);

create table if not exists public.friendships (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references auth.users(id) on delete cascade,
  addressee_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted','declined','blocked')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint friendships_not_self check (requester_id <> addressee_id),
  constraint friendships_unique_pair unique (requester_id, addressee_id)
);

create table if not exists public.multiplayer_invites (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade,
  recipient_id uuid not null references auth.users(id) on delete cascade,
  game_key text not null check (game_key in ('tictactoe')),
  room_code text not null,
  status text not null default 'pending' check (status in ('pending','accepted','declined','expired')),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '15 minutes',
  constraint invites_not_self check (sender_id <> recipient_id)
);

alter table public.player_profiles enable row level security;
alter table public.match_history enable row level security;
alter table public.friendships enable row level security;
alter table public.multiplayer_invites enable row level security;

-- Public profile fields are readable for player discovery/leaderboard display.
drop policy if exists "Profiles are publicly readable" on public.player_profiles;
create policy "Profiles are publicly readable"
  on public.player_profiles for select using (true);

drop policy if exists "Players insert their own profile" on public.player_profiles;
create policy "Players insert their own profile"
  on public.player_profiles for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Players update their own profile" on public.player_profiles;
create policy "Players update their own profile"
  on public.player_profiles for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- A player can read their own match history. Inserts are owner-only.
drop policy if exists "Players read own matches" on public.match_history;
create policy "Players read own matches"
  on public.match_history for select to authenticated
  using (auth.uid() = player_id);

drop policy if exists "Players insert own matches" on public.match_history;
create policy "Players insert own matches"
  on public.match_history for insert to authenticated
  with check (auth.uid() = player_id);

-- Friendship participants can see and update requests involving themselves.
drop policy if exists "Participants read friendships" on public.friendships;
create policy "Participants read friendships"
  on public.friendships for select to authenticated
  using (auth.uid() = requester_id or auth.uid() = addressee_id);

drop policy if exists "Players send friend requests" on public.friendships;
create policy "Players send friend requests"
  on public.friendships for insert to authenticated
  with check (auth.uid() = requester_id);

drop policy if exists "Recipients respond to friend requests" on public.friendships;
create policy "Recipients respond to friend requests"
  on public.friendships for update to authenticated
  using (auth.uid() = addressee_id)
  with check (auth.uid() = addressee_id);

-- Only sender/recipient can read an invite; sender creates, recipient responds.
drop policy if exists "Invite participants read invites" on public.multiplayer_invites;
create policy "Invite participants read invites"
  on public.multiplayer_invites for select to authenticated
  using (auth.uid() = sender_id or auth.uid() = recipient_id);

drop policy if exists "Players create invites" on public.multiplayer_invites;
create policy "Players create invites"
  on public.multiplayer_invites for insert to authenticated
  with check (auth.uid() = sender_id);

drop policy if exists "Invite recipients respond" on public.multiplayer_invites;
create policy "Invite recipients respond"
  on public.multiplayer_invites for update to authenticated
  using (auth.uid() = recipient_id)
  with check (auth.uid() = recipient_id);

-- Read-only leaderboard view. It ranks by recorded wins and total matches.
create or replace view public.global_leaderboard
with (security_invoker = true) as
select
  p.user_id,
  p.username,
  p.avatar,
  count(m.id) filter (where m.outcome = 'win')::integer as wins,
  count(m.id)::integer as matches,
  coalesce(max(m.played_at), p.created_at) as last_active
from public.player_profiles p
left join public.match_history m on m.player_id = p.user_id
group by p.user_id, p.username, p.avatar, p.created_at;

grant select on public.global_leaderboard to anon, authenticated;

-- NOTE: Never trust browser-submitted coin/XP totals for a competitive leaderboard.
-- Add a server-side Edge Function or validated database RPC before publishing rewards.
