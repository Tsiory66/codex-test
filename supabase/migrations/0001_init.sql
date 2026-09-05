-- Manitra: portable Supabase/Postgres schema. This migration only relies on
-- Postgres, Supabase Auth's auth.users table, RLS, and the pgcrypto UUID helper.
create extension if not exists pgcrypto;

create table public.communes (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  arrondissement text not null
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 2 and 50),
  birthdate date not null,
  gender text not null,
  seeking_genders text[] not null default '{}',
  bio text not null default '' check (char_length(bio) <= 500),
  commune text references public.communes(name),
  latitude double precision,
  longitude double precision,
  avatar_url text,
  created_at timestamptz not null default now()
);

create table public.availabilities (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  type text not null check (type in ('live', 'scheduled')),
  expires_at timestamptz,
  scheduled_label text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  constraint availability_shape check (
    (type = 'live' and expires_at is not null and scheduled_label is null)
    or (type = 'scheduled' and expires_at is null and scheduled_label is not null)
  )
);
create index availabilities_active_expiry_idx on public.availabilities (is_active, expires_at) where is_active;
create index availabilities_profile_idx on public.availabilities (profile_id, created_at desc);

create table public.search_preferences (
  profile_id uuid primary key references public.profiles(id) on delete cascade,
  commune_filter text[] not null default '{}',
  radius_km numeric(6,2) not null default 15 check (radius_km between 1 and 100),
  age_min smallint not null default 18 check (age_min between 18 and 99),
  age_max smallint not null default 99 check (age_max between 18 and 99),
  availability_types text[] not null default array['live','scheduled']::text[] check (availability_types <@ array['live','scheduled']::text[]),
  min_minutes_remaining integer not null default 0 check (min_minutes_remaining between 0 and 1440),
  sort_by text not null default 'urgency' check (sort_by in ('urgency', 'distance', 'recently_active', 'new_profiles')),
  check (age_min <= age_max)
);

create table public.swipes (
  id uuid primary key default gen_random_uuid(),
  swiper_id uuid not null references public.profiles(id) on delete cascade,
  swiped_id uuid not null references public.profiles(id) on delete cascade,
  direction text not null check (direction in ('like', 'pass')),
  created_at timestamptz not null default now(),
  unique (swiper_id, swiped_id), check (swiper_id <> swiped_id)
);
create index swipes_reciprocal_like_idx on public.swipes (swiper_id, swiped_id) where direction = 'like';

create table public.matches (
  id uuid primary key default gen_random_uuid(),
  profile_a uuid not null references public.profiles(id) on delete cascade,
  profile_b uuid not null references public.profiles(id) on delete cascade,
  matched_at timestamptz not null default now(),
  check (profile_a < profile_b), unique (profile_a, profile_b)
);
create index matches_profile_a_idx on public.matches(profile_a);
create index matches_profile_b_idx on public.matches(profile_b);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  content text not null check (char_length(content) between 1 and 2000),
  created_at timestamptz not null default now(),
  read_at timestamptz
);
create index messages_match_created_idx on public.messages(match_id, created_at);

create table public.response_windows (
  id uuid primary key default gen_random_uuid(),
  availability_id uuid not null references public.availabilities(id) on delete cascade,
  responder_id uuid not null references public.profiles(id) on delete cascade,
  opened_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '60 seconds'),
  responded boolean not null default false,
  xp_awarded integer not null default 0 check (xp_awarded >= 0),
  check (expires_at = opened_at + interval '60 seconds'), unique (availability_id, responder_id)
);

create table public.gamification_stats (
  profile_id uuid primary key references public.profiles(id) on delete cascade,
  streak_count integer not null default 0 check (streak_count >= 0),
  total_xp integer not null default 0 check (total_xp >= 0),
  last_response_at timestamptz
);

-- Two reciprocal likes create exactly one canonicalised match, even under races.
create or replace function public.create_match_on_reciprocal_like()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.direction = 'like' and exists (
    select 1 from public.swipes
    where swiper_id = new.swiped_id and swiped_id = new.swiper_id and direction = 'like'
  ) then
    insert into public.matches (profile_a, profile_b)
    values (least(new.swiper_id, new.swiped_id), greatest(new.swiper_id, new.swiped_id))
    on conflict (profile_a, profile_b) do nothing;
  end if;
  return new;
end;
$$;
create trigger swipes_create_match after insert or update of direction on public.swipes
for each row execute function public.create_match_on_reciprocal_like();

-- Server-side discovery keeps private profile rows protected by RLS. Coordinates
-- use a portable planar approximation; callers may pass NULL for their position.
create or replace function public.discover_profiles(
  p_communes text[] default '{}', p_radius_km numeric default null,
  p_latitude double precision default null, p_longitude double precision default null,
  p_age_min integer default 18, p_age_max integer default 99,
  p_types text[] default array['live','scheduled']::text[], p_min_minutes integer default 0,
  p_sort text default 'urgency'
) returns table (profile_id uuid, display_name text, birthdate date, gender text, bio text, commune text,
                 latitude double precision, longitude double precision, avatar_url text, availability_id uuid,
                 availability_type text, expires_at timestamptz, scheduled_label text, created_at timestamptz,
                 distance_km numeric)
language sql stable security definer set search_path = public as $$
  select p.id, p.display_name, p.birthdate, p.gender, p.bio, p.commune, p.latitude, p.longitude, p.avatar_url,
         a.id, a.type, a.expires_at, a.scheduled_label, a.created_at,
         case when p_latitude is null or p_longitude is null or p.latitude is null or p.longitude is null then null
              else sqrt(power((p.latitude - p_latitude) * 111.0, 2) + power((p.longitude - p_longitude) * 111.0 * cos(radians(p_latitude)), 2)) end
  from public.availabilities a join public.profiles p on p.id = a.profile_id
  where a.is_active and (a.type = 'scheduled' or a.expires_at > now()) and p.id <> auth.uid()
    and (cardinality(p_communes) = 0 or p.commune = any(p_communes))
    and extract(year from age(current_date, p.birthdate)) between p_age_min and p_age_max
    and a.type = any(p_types)
    and (a.type <> 'live' or a.expires_at >= now() + make_interval(mins => p_min_minutes))
    and (p_radius_km is null or p_latitude is null or p_longitude is null or p.latitude is null or p.longitude is null
      or sqrt(power((p.latitude - p_latitude) * 111.0, 2) + power((p.longitude - p_longitude) * 111.0 * cos(radians(p_latitude)), 2)) <= p_radius_km)
  order by case when p_sort = 'urgency' then a.expires_at end asc nulls last,
           case when p_sort = 'distance' then sqrt(power((p.latitude - p_latitude) * 111.0, 2) + power((p.longitude - p_longitude) * 111.0 * cos(radians(p_latitude)), 2)) end asc nulls last,
           case when p_sort = 'new_profiles' then p.created_at end desc nulls last, a.created_at desc;
$$;

alter table public.communes enable row level security;
alter table public.profiles enable row level security;
alter table public.availabilities enable row level security;
alter table public.search_preferences enable row level security;
alter table public.swipes enable row level security;
alter table public.matches enable row level security;
alter table public.messages enable row level security;
alter table public.response_windows enable row level security;
alter table public.gamification_stats enable row level security;

create policy "authenticated users read communes" on public.communes for select to authenticated using (true);
create policy "users manage own profile" on public.profiles for all to authenticated using (id = auth.uid()) with check (id = auth.uid());
create policy "authenticated users read active availability" on public.availabilities for select to authenticated using (is_active and (type = 'scheduled' or expires_at > now()));
create policy "owners manage availability" on public.availabilities for all to authenticated using (profile_id = auth.uid()) with check (profile_id = auth.uid());
create policy "users manage own preferences" on public.search_preferences for all to authenticated using (profile_id = auth.uid()) with check (profile_id = auth.uid());
create policy "users read own swipes" on public.swipes for select to authenticated using (swiper_id = auth.uid());
create policy "users create own swipes" on public.swipes for insert to authenticated with check (swiper_id = auth.uid());
create policy "users update own swipes" on public.swipes for update to authenticated using (swiper_id = auth.uid()) with check (swiper_id = auth.uid());
create policy "users delete own swipes" on public.swipes for delete to authenticated using (swiper_id = auth.uid());
create policy "members read matches" on public.matches for select to authenticated using (profile_a = auth.uid() or profile_b = auth.uid());
create policy "members read messages" on public.messages for select to authenticated using (exists (select 1 from public.matches m where m.id = match_id and auth.uid() in (m.profile_a, m.profile_b)));
create policy "members send messages" on public.messages for insert to authenticated with check (sender_id = auth.uid() and exists (select 1 from public.matches m where m.id = match_id and auth.uid() in (m.profile_a, m.profile_b)));
create policy "recipients mark messages read" on public.messages for update to authenticated using (exists (select 1 from public.matches m where m.id = match_id and auth.uid() in (m.profile_a, m.profile_b))) with check (exists (select 1 from public.matches m where m.id = match_id and auth.uid() in (m.profile_a, m.profile_b)));
create policy "users manage own response windows" on public.response_windows for all to authenticated using (responder_id = auth.uid()) with check (responder_id = auth.uid());
create policy "users manage own stats" on public.gamification_stats for all to authenticated using (profile_id = auth.uid()) with check (profile_id = auth.uid());

insert into public.communes (name, arrondissement) values
('Analakely','1er'),('Antaninarenina','1er'),('Tsaralalàna','1er'),('Isotry','1er'),('Behoririka','1er'),
('Anosy','1er'),('Mahamasina','1er'),('Andravoahangy','2e'),('Ankadifotsy','2e'),('67 Ha','2e'),
('Ampefiloha','1er'),('Ankorondrano','3e'),('Androhibe','3e'),('Ivandry','3e'),('Ankatso','2e'),
('Alarobia','3e'),('Ambatobe','3e'),('Ambohipo','2e'),('Ivato','6e'),('Tanjombato','4e');
