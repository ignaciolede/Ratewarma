-- Ratewarma — todo lo que necesita la base, en un solo archivo.
-- Supabase → SQL Editor → New query → pegar todo → Run. Se puede correr de nuevo sin romper nada.
--
-- Va en el MISMO proyecto de Supabase que Directo al grano: comparte las cuentas (mismo mail y contraseña),
-- el @usuario (tabla profiles) y la función maps-link con la clave de Google. Las reviews de shawarma
-- viven en tablas propias con prefijo rw_, así que no se mezclan con las de café.
--
-- Cada fila pertenece a un usuario (user_id) y Row Level Security hace que cada uno vea y toque solo lo suyo.
-- Lo que ven otros (Global y Personas): tu @usuario y, por cada shawarmería, nombre, barrio, dirección,
-- ubicación, tu nota promedio y cantidad de visitas. Nunca tu mail, el texto de tus reviews ni tu wishlist.

-- ================= tablas =================

-- ---------- shawarmerías ----------
create table if not exists public.rw_spots (
  user_id           uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id                text not null,
  name              text not null check (char_length(name) between 1 and 200),
  barrio            text not null default '',
  address           text not null default '',
  lat               double precision,
  lng               double precision,
  place_id          text,   -- id del lugar en OpenStreetMap (junta la misma shawarmería entre usuarios)
  maps_url          text,   -- link de Google Maps que pegaron
  google_place_id   text,   -- id del lugar en Google Places (se puede guardar sin límite)
  google_checked_at bigint, -- cuándo se pidió su ubicación (Google permite guardarla 30 días: se renueva cada 25)
  created_at        bigint not null default (extract(epoch from now()) * 1000)::bigint,
  primary key (user_id, id)
);

-- ---------- visitas (cada review) ----------
create table if not exists public.rw_visits (
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id         text not null,
  spot_id    text not null,
  score      numeric(4,2) not null check (score between 1 and 10), -- hasta dos decimales (8,75)
  visited_on date not null,
  format     text,   -- pan árabe, lafa, al plato…
  meat       text,   -- pollo, carne, cordero, mixto…
  aspects    jsonb not null default '{}'::jsonb, -- carne, pan, salsas, tamano, precio (1 a 5)
  review     text not null default '',
  extra      jsonb,  -- ¿algo más?: { name, score, text }
  created_at bigint not null default (extract(epoch from now()) * 1000)::bigint,
  primary key (user_id, id),
  -- borrar una shawarmería borra sus visitas
  foreign key (user_id, spot_id) references public.rw_spots (user_id, id) on delete cascade
);
create index if not exists rw_visits_spot_idx on public.rw_visits (user_id, spot_id);
-- si la tabla se creó antes con notas enteras: pasa a dos decimales
alter table public.rw_visits alter column score type numeric(4,2);

-- ---------- wishlist ----------
create table if not exists public.rw_wishlist (
  user_id           uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id                text not null,
  name              text not null check (char_length(name) between 1 and 200),
  barrio            text not null default '',
  why               text not null default '',
  address           text not null default '',
  lat               double precision,
  lng               double precision,
  maps_url          text,
  google_place_id   text,
  google_checked_at bigint,
  saved_at          date not null default current_date,
  created_at        bigint not null default (extract(epoch from now()) * 1000)::bigint,
  primary key (user_id, id)
);

-- ---------- seguridad: cada usuario, lo suyo ----------
alter table public.rw_spots    enable row level security;
alter table public.rw_visits   enable row level security;
alter table public.rw_wishlist enable row level security;

drop policy if exists "rw_spots: dueño" on public.rw_spots;
create policy "rw_spots: dueño" on public.rw_spots for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

drop policy if exists "rw_visits: dueño" on public.rw_visits;
create policy "rw_visits: dueño" on public.rw_visits for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

drop policy if exists "rw_wishlist: dueño" on public.rw_wishlist;
create policy "rw_wishlist: dueño" on public.rw_wishlist for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.rw_spots, public.rw_visits, public.rw_wishlist to authenticated;
revoke all on public.rw_spots, public.rw_visits, public.rw_wishlist from anon;

-- ================= perfil público: @usuario único =================
-- Compartido con Directo al grano. Si ya corriste comunidad.sql allá, esto no cambia nada.
-- Formato: 3 a 20 caracteres; minúsculas, números, punto y guion bajo; no empieza ni termina en punto.
create table if not exists public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  username   text,
  created_at timestamptz not null default now()
);
alter table public.profiles add column if not exists username text;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'profiles_username_format') then
    alter table public.profiles add constraint profiles_username_format
      check (username ~ '^[a-z0-9_][a-z0-9_.]{1,18}[a-z0-9_]$');
  end if;
end $$;
create unique index if not exists profiles_username_key on public.profiles (username);
alter table public.profiles enable row level security;

drop policy if exists "profiles: leer" on public.profiles;
create policy "profiles: leer" on public.profiles for select to authenticated using (true);
drop policy if exists "profiles: crear el propio" on public.profiles;
create policy "profiles: crear el propio" on public.profiles for insert to authenticated
  with check ((select auth.uid()) = id);
drop policy if exists "profiles: editar el propio" on public.profiles;
create policy "profiles: editar el propio" on public.profiles for update to authenticated
  using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

grant select, insert, update on public.profiles to authenticated;
revoke all on public.profiles from anon;

-- cada cuenta nueva arranca con su perfil y el @ que eligió al registrarse
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
declare u text := lower(new.raw_user_meta_data ->> 'username');
begin
  if u is null or u !~ '^[a-z0-9_][a-z0-9_.]{1,18}[a-z0-9_]$' then u := null; end if;
  begin
    insert into public.profiles (id, username) values (new.id, u) on conflict (id) do nothing;
  exception when unique_violation then
    insert into public.profiles (id, username) values (new.id, null) on conflict (id) do nothing;
  end;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

insert into public.profiles (id) select id from auth.users on conflict (id) do nothing;

create or replace function public.username_available(u text)
returns boolean language sql stable security definer set search_path = '' as $$
  select lower(u) ~ '^[a-z0-9_][a-z0-9_.]{1,18}[a-z0-9_]$'
    and not exists (select 1 from public.profiles p where p.username = lower(u) and p.id is distinct from (select auth.uid()));
$$;
revoke all on function public.username_available(text) from public;
grant execute on function public.username_available(text) to anon, authenticated;

-- ================= comunidad de Ratewarma =================

-- clave para juntar la misma shawarmería de distintas personas:
-- el id de OpenStreetMap si lo hay; si no, el de Google; si no, el nombre + la ubicación redondeada (~100 m)
create or replace function public.rw_spot_key(p_place_id text, p_google_id text, p_name text, p_lat double precision, p_lng double precision)
returns text language sql immutable set search_path = '' as $$
  select coalesce(
    nullif(p_place_id, ''),
    nullif(p_google_id, ''),
    lower(trim(p_name)) || '@' || coalesce(round(p_lat::numeric, 3)::text || ',' || round(p_lng::numeric, 3)::text, '')
  );
$$;

-- buscar personas por @ (q vacío: las más activas en Ratewarma)
drop function if exists public.rw_search_users(text);
create function public.rw_search_users(q text)
returns table (id uuid, username text, cafes int, visits int)
language sql stable security definer set search_path = '' as $$
  with t as (select lower(ltrim(trim(coalesce(q, '')), '@')) as q)
  select p.id, p.username,
    (select count(*)::int from public.rw_spots s where s.user_id = p.id) as cafes,
    (select count(*)::int from public.rw_visits v where v.user_id = p.id) as visits
  from public.profiles p, t
  where p.username is not null
    and p.username like '%' || replace(replace(replace(t.q, '\', '\'), '%', '\%'), '_', '\_') || '%'
  order by (p.username = t.q) desc, (p.username like replace(replace(replace(t.q, '\', '\'), '%', '\%'), '_', '\_') || '%') desc, visits desc, p.username
  limit 30;
$$;

-- ranking de una persona
drop function if exists public.rw_user_ranking(uuid);
create function public.rw_user_ranking(uid uuid)
returns table (cafe_id text, place_key text, name text, barrio text, address text, lat double precision, lng double precision,
               score numeric, visits int, last_visit date)
language sql stable security definer set search_path = '' as $$
  select s.id, public.rw_spot_key(s.place_id, s.google_place_id, s.name, s.lat, s.lng), s.name, s.barrio, s.address, s.lat, s.lng,
    round(avg(v.score), 2), count(*)::int, max(v.visited_on)
  from public.rw_spots s
  join public.rw_visits v on v.user_id = s.user_id and v.spot_id = s.id
  where s.user_id = uid
  group by s.user_id, s.id
  order by avg(v.score) desc, count(*) desc, s.name;
$$;

-- ranking global: nota = promedio de las notas de cada persona (cada una pesa uno, vaya una vez o veinte)
drop function if exists public.rw_global_ranking();
create function public.rw_global_ranking()
returns table (place_key text, name text, barrio text, address text, lat double precision, lng double precision,
               score numeric, people int, visits int, my_cafe_id text, my_score numeric)
language sql stable security definer set search_path = '' as $$
  with per_user as (
    select public.rw_spot_key(s.place_id, s.google_place_id, s.name, s.lat, s.lng) as k,
      s.user_id, s.id, s.name, s.barrio, s.address, s.lat, s.lng,
      avg(v.score) as sc, count(*) as n
    from public.rw_spots s
    join public.rw_visits v on v.user_id = s.user_id and v.spot_id = s.id
    group by s.user_id, s.id
  )
  select k,
    (array_agg(name order by n desc))[1],
    (array_agg(barrio order by (barrio = ''), n desc))[1],
    (array_agg(address order by (address = ''), n desc))[1],
    avg(lat), avg(lng),
    round(avg(sc), 2), count(distinct user_id)::int, sum(n)::int,
    (array_agg(id) filter (where user_id = (select auth.uid())))[1],
    round(avg(sc) filter (where user_id = (select auth.uid())), 2)
  from per_user
  group by k
  order by avg(sc) desc, count(distinct user_id) desc, sum(n) desc, 2
  limit 200;
$$;

revoke all on function public.rw_search_users(text), public.rw_user_ranking(uuid), public.rw_global_ranking() from public, anon;
grant execute on function public.rw_search_users(text), public.rw_user_ranking(uuid), public.rw_global_ranking() to authenticated;

-- que la API de Supabase vea todo lo nuevo ya mismo
notify pgrst, 'reload schema';
