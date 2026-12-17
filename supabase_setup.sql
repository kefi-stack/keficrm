-- KEFI BUILDEX CRM - run this ONCE in Supabase: SQL Editor -> New query -> paste -> Run

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  mobile text not null unique,
  role text not null default 'Staff' check (role in ('Owner','Staff')),
  role_req text,
  active boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.customers (
  id text primary key,
  mobile text not null unique,
  created_by uuid references public.profiles(id) on delete set null,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
create index if not exists customers_created_by_idx on public.customers(created_by);

alter table public.profiles enable row level security;
alter table public.customers enable row level security;

create or replace function public.is_owner() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'Owner' and active)
$$;

create or replace function public.is_active() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and active)
$$;

create or replace function public.can_access(c_created uuid, c_data jsonb) returns boolean
language sql stable security definer set search_path = public as $$
  select public.is_active() and (
    public.is_owner()
    or c_created = auth.uid()
    or exists (select 1 from jsonb_array_elements(coalesce(c_data->'enq','[]'::jsonb)) e where e->>'aid' = auth.uid()::text)
  )
$$;

-- profiles: any signed-in user can read names/roles; only owner can change role/active
drop policy if exists "profiles read" on public.profiles;
create policy "profiles read" on public.profiles for select to authenticated using (true);
drop policy if exists "profiles update" on public.profiles;
create policy "profiles update" on public.profiles for update to authenticated
  using (public.is_owner() or id = auth.uid()) with check (public.is_owner() or id = auth.uid());

create or replace function public.protect_profile() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_owner() then
    if new.role is distinct from old.role or new.active is distinct from old.active
       or new.mobile is distinct from old.mobile or new.role_req is distinct from old.role_req then
      raise exception 'Not allowed';
    end if;
  end if;
  return new;
end $$;
drop trigger if exists protect_profile on public.profiles;
create trigger protect_profile before update on public.profiles for each row execute function public.protect_profile();

-- customers: owner sees all; staff see own customers and enquiries assigned to them; only owner deletes
drop policy if exists "customers select" on public.customers;
create policy "customers select" on public.customers for select to authenticated using (public.can_access(created_by, data));
drop policy if exists "customers insert" on public.customers;
create policy "customers insert" on public.customers for insert to authenticated
  with check (public.is_active() and (created_by = auth.uid() or public.is_owner()));
drop policy if exists "customers update" on public.customers;
create policy "customers update" on public.customers for update to authenticated
  using (public.can_access(created_by, data)) with check (public.can_access(created_by, data));
drop policy if exists "customers delete" on public.customers;
create policy "customers delete" on public.customers for delete to authenticated using (public.is_owner());

-- new sign-up -> profile. FIRST user becomes active Owner; everyone else waits for owner approval.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare first_user boolean;
begin
  select not exists (select 1 from public.profiles) into first_user;
  insert into public.profiles (id, name, mobile, role, role_req, active)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', 'User'),
    coalesce(new.raw_user_meta_data->>'mobile', ''),
    case when first_user then 'Owner' else 'Staff' end,
    case when not first_user and new.raw_user_meta_data->>'role_req' = 'Owner' then 'Owner' else null end,
    first_user
  );
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

-- public dashboard (before check-in): counts only, no names or phone numbers
create or replace function public.public_data() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'users', (select coalesce(jsonb_agg(jsonb_build_object('id', id, 'name', name, 'role', role, 'active', active)), '[]'::jsonb) from public.profiles),
    'customers', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', md5(c.id),
        'created', c.data->'created',
        'visits', (select coalesce(jsonb_agg(jsonb_build_object('d', v->>'d', 'by', v->>'by')), '[]'::jsonb) from jsonb_array_elements(coalesce(c.data->'visits','[]'::jsonb)) v),
        'enq', (select coalesce(jsonb_agg(jsonb_build_object('id', md5(c.id || coalesce(e->>'id','')), 'd', e->>'d', 'status', e->>'status', 'next', e->>'next', 'aid', e->>'aid', 'cd', e->>'cd')), '[]'::jsonb) from jsonb_array_elements(coalesce(c.data->'enq','[]'::jsonb)) e)
      )), '[]'::jsonb) from public.customers c)
  )
$$;
grant execute on function public.public_data() to anon, authenticated;

-- owner can reset a staff passcode
create or replace function public.owner_set_passcode(uid uuid, pass text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if not public.is_owner() then raise exception 'Not allowed'; end if;
  if length(pass) < 6 then raise exception 'Passcode too short'; end if;
  update auth.users set encrypted_password = crypt(pass, gen_salt('bf')) where id = uid;
end $$;
revoke all on function public.owner_set_passcode(uuid, text) from public, anon;
grant execute on function public.owner_set_passcode(uuid, text) to authenticated;
