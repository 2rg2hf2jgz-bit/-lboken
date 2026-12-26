-- Ölboken: databas för iPhone-appen.
-- Kör hela filen i Supabase: SQL Editor › New query › klistra in › Run.

-- Profiler: ett användarnamn per konto, sökbart för inloggade.
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null unique check (username ~ '^[a-z0-9_.]{3,24}$'),
  display_name text not null check (char_length(display_name) between 1 and 40),
  created_at timestamptz not null default now()
);

-- Betyg: ett per person och öl.
create table if not exists public.ratings (
  user_id uuid not null references auth.users (id) on delete cascade,
  beer_id text not null check (char_length(beer_id) <= 200),
  r numeric(2,1) not null check (r between 0.5 and 5),
  sub jsonb not null default '{}'::jsonb,
  serv text not null default '' check (char_length(serv) <= 20),
  place text not null default '' check (char_length(place) <= 80),
  d text not null default '' check (char_length(d) <= 10),
  c text not null default '' check (char_length(c) <= 2000),
  t bigint not null default 0,
  primary key (user_id, beer_id)
);

-- Öl som användarna själva lagt till.
create table if not exists public.custom_beers (
  user_id uuid not null references auth.users (id) on delete cascade,
  key text not null check (char_length(key) <= 40),
  n text not null check (char_length(n) between 1 and 80),
  b text not null default '' check (char_length(b) <= 80),
  s text not null default 'other' check (char_length(s) <= 20),
  c text not null default '' check (char_length(c) <= 4),
  r text not null default '' check (char_length(r) <= 60),
  a numeric(4,1) not null default 0 check (a between 0 and 70),
  primary key (user_id, key)
);

-- Vänskaper: en förfrågan som mottagaren godkänner.
create table if not exists public.friendships (
  requester uuid not null references auth.users (id) on delete cascade,
  addressee uuid not null references auth.users (id) on delete cascade,
  status text not null default 'pending' check (status in ('pending', 'accepted')),
  created_at timestamptz not null default now(),
  primary key (requester, addressee),
  check (requester <> addressee)
);

-- Skål på en väns betyg.
create table if not exists public.cheers (
  user_id uuid not null references auth.users (id) on delete cascade,
  owner_id uuid not null references auth.users (id) on delete cascade,
  beer_id text not null check (char_length(beer_id) <= 200),
  primary key (user_id, owner_id, beer_id)
);

-- Är två personer vänner (godkänd förfrågan åt något håll)?
create or replace function public.are_friends(a uuid, b uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.friendships
    where status = 'accepted'
      and ((requester = a and addressee = b) or (requester = b and addressee = a))
  );
$$;

-- Snittbetyg per öl från alla användare, utan att visa vem som gett vad.
create or replace function public.beer_stats()
returns table (beer_id text, avg_r numeric, n bigint)
language sql stable security definer set search_path = public as $$
  select beer_id, round(avg(r), 2), count(*) from public.ratings group by beer_id;
$$;

-- Radera sitt eget konto (krav i App Store). Allt annat raderas via "on delete cascade".
create or replace function public.delete_account()
returns void language sql security definer set search_path = public as $$
  delete from auth.users where id = auth.uid();
$$;

alter table public.profiles enable row level security;
alter table public.ratings enable row level security;
alter table public.custom_beers enable row level security;
alter table public.friendships enable row level security;
alter table public.cheers enable row level security;

drop policy if exists "profiles read" on public.profiles;
drop policy if exists "profiles insert own" on public.profiles;
drop policy if exists "profiles update own" on public.profiles;
create policy "profiles read" on public.profiles for select to authenticated using (true);
create policy "profiles insert own" on public.profiles for insert to authenticated with check (id = auth.uid());
create policy "profiles update own" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "ratings read own and friends" on public.ratings;
drop policy if exists "ratings write own" on public.ratings;
create policy "ratings read own and friends" on public.ratings for select to authenticated
  using (user_id = auth.uid() or public.are_friends(auth.uid(), user_id));
create policy "ratings write own" on public.ratings for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "custom read own and friends" on public.custom_beers;
drop policy if exists "custom write own" on public.custom_beers;
create policy "custom read own and friends" on public.custom_beers for select to authenticated
  using (user_id = auth.uid() or public.are_friends(auth.uid(), user_id));
create policy "custom write own" on public.custom_beers for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "friendships read own" on public.friendships;
drop policy if exists "friendships request" on public.friendships;
drop policy if exists "friendships accept" on public.friendships;
drop policy if exists "friendships remove" on public.friendships;
create policy "friendships read own" on public.friendships for select to authenticated
  using (auth.uid() in (requester, addressee));
create policy "friendships request" on public.friendships for insert to authenticated
  with check (requester = auth.uid() and status = 'pending');
create policy "friendships accept" on public.friendships for update to authenticated
  using (addressee = auth.uid()) with check (addressee = auth.uid() and status = 'accepted');
create policy "friendships remove" on public.friendships for delete to authenticated
  using (auth.uid() in (requester, addressee));

drop policy if exists "cheers read" on public.cheers;
drop policy if exists "cheers write own" on public.cheers;
drop policy if exists "cheers delete own" on public.cheers;
create policy "cheers read" on public.cheers for select to authenticated
  using (user_id = auth.uid() or owner_id = auth.uid() or public.are_friends(auth.uid(), user_id));
create policy "cheers write own" on public.cheers for insert to authenticated
  with check (user_id = auth.uid() and (owner_id = auth.uid() or public.are_friends(auth.uid(), owner_id)));
create policy "cheers delete own" on public.cheers for delete to authenticated using (user_id = auth.uid());

grant select, insert, update, delete on public.profiles, public.ratings, public.custom_beers, public.cheers to authenticated;
-- Vänskaper: bara status får ändras (så att ingen kan byta ut vem förfrågan gäller).
grant select, insert, delete on public.friendships to authenticated;
revoke update on public.friendships from authenticated;
grant update (status) on public.friendships to authenticated;
revoke execute on function public.delete_account() from public, anon;
grant execute on function public.delete_account() to authenticated;
grant execute on function public.beer_stats() to authenticated;
grant execute on function public.are_friends(uuid, uuid) to authenticated;
