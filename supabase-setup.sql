create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'customer' check (role in ('admin', 'customer')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create or replace function public.is_jomi_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles
    where id = (select auth.uid())
      and role = 'admin'
  );
$$;

revoke all on function public.is_jomi_admin() from public;
grant execute on function public.is_jomi_admin() to anon, authenticated;

create or replace function public.handle_new_jomi_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, email, role)
  values (new.id, new.email, 'customer')
  on conflict (id) do update set email = excluded.email;
  return new;
end;
$$;

drop trigger if exists jomi_new_profile on auth.users;
create trigger jomi_new_profile
  after insert on auth.users
  for each row execute procedure public.handle_new_jomi_profile();

insert into public.profiles (id, email, role)
select
  id,
  email,
  case
    when id in (
      '2b49552a-4e07-4c47-ab45-4addd140dc3b'::uuid,
      '6ba1f8f0-d2d0-4729-8e11-203d8f8cf094'::uuid
    ) then 'admin'
    else 'customer'
  end
from auth.users
on conflict (id) do update
set email = excluded.email,
    role = case
      when excluded.role = 'admin' then 'admin'
      else public.profiles.role
    end;

drop policy if exists "JOMI users can read their own profile" on public.profiles;
create policy "JOMI users can read their own profile"
  on public.profiles for select
  to authenticated
  using (id = (select auth.uid()) or public.is_jomi_admin());

grant select on public.profiles to authenticated;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 100),
  category text not null,
  price_cop integer check (price_cop is null or price_cop >= 0),
  description text not null check (char_length(description) between 1 and 500),
  image_path text,
  ring_sizes integer[] not null default '{}',
  chain_lengths_cm integer[] not null default '{}',
  gold_type text,
  stock_quantity integer,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.products
  add column if not exists ring_sizes integer[] not null default '{}';
alter table public.products
  add column if not exists chain_lengths_cm integer[] not null default '{}';
alter table public.products
  add column if not exists gold_type text;
alter table public.products
  add column if not exists stock_quantity integer;

alter table public.products drop constraint if exists products_category_check;
alter table public.products
  add constraint products_category_check
  check (category in (
    'collares', 'anillos', 'dijes', 'aretes', 'topos', 'pulseras',
    'pulseras_tejidas', 'tobilleras', 'balineria', 'otros'
  ));

alter table public.products drop constraint if exists products_ring_sizes_range_check;
alter table public.products
  add constraint products_ring_sizes_range_check
  check (array_position(ring_sizes, null) is null and ring_sizes <@ array[3,4,5,6,7,8,9,10,11,12,13,14]);

alter table public.products drop constraint if exists products_chain_lengths_cm_range_check;
alter table public.products
  add constraint products_chain_lengths_cm_range_check
  check (array_position(chain_lengths_cm, null) is null and chain_lengths_cm <@ array[40,45,50,55,60,65]);

alter table public.products drop constraint if exists products_gold_type_check;
update public.products
set gold_type = 'oro_18k_nacional'
where gold_type = 'oro_18k_750';
alter table public.products
  add constraint products_gold_type_check
  check (gold_type is null or gold_type in ('oro_18k_nacional', 'oro_italiano_750'));

alter table public.products drop constraint if exists products_stock_quantity_check;
alter table public.products
  add constraint products_stock_quantity_check
  check (stock_quantity is null or stock_quantity >= 0);

alter table public.products enable row level security;

drop policy if exists "JOMI products are public to read" on public.products;
create policy "JOMI products are public to read"
  on public.products for select
  to anon, authenticated
  using (is_active = true or public.is_jomi_admin());

drop policy if exists "JOMI signed-in managers can manage products" on public.products;
create policy "JOMI signed-in managers can manage products"
  on public.products for all
  to authenticated
  using (public.is_jomi_admin())
  with check (public.is_jomi_admin());

create table if not exists public.campaigns (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 100),
  description text not null check (char_length(description) between 1 and 500),
  image_path text,
  media_path text,
  media_type text not null default 'image' check (media_type in ('image', 'video')),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  available_quantity integer check (available_quantity is null or available_quantity >= 0),
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  constraint campaigns_valid_dates check (ends_at > starts_at)
);

alter table public.campaigns
  add column if not exists media_path text;
alter table public.campaigns
  add column if not exists media_type text not null default 'image'
  check (media_type in ('image', 'video'));

alter table public.campaigns enable row level security;

drop policy if exists "JOMI published campaigns are public to read" on public.campaigns;
create policy "JOMI published campaigns are public to read"
  on public.campaigns for select
  to anon, authenticated
  using (is_published = true or public.is_jomi_admin());

drop policy if exists "JOMI admins can manage campaigns" on public.campaigns;
create policy "JOMI admins can manage campaigns"
  on public.campaigns for all
  to authenticated
  using (public.is_jomi_admin())
  with check (public.is_jomi_admin());

grant select on public.campaigns to anon, authenticated;
grant insert, update, delete on public.campaigns to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'jomi-products',
  'jomi-products',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = true,
    file_size_limit = 5242880,
    allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp'];

drop policy if exists "JOMI product photos are public to read" on storage.objects;
create policy "JOMI product photos are public to read"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'jomi-products');

drop policy if exists "JOMI signed-in managers can upload product photos" on storage.objects;
create policy "JOMI signed-in managers can upload product photos"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'jomi-products' and public.is_jomi_admin());

drop policy if exists "JOMI signed-in managers can update product photos" on storage.objects;
create policy "JOMI signed-in managers can update product photos"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'jomi-products' and public.is_jomi_admin())
  with check (bucket_id = 'jomi-products' and public.is_jomi_admin());

drop policy if exists "JOMI signed-in managers can delete product photos" on storage.objects;
create policy "JOMI signed-in managers can delete product photos"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'jomi-products' and public.is_jomi_admin());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'jomi-campaign-media',
  'jomi-campaign-media',
  true,
  26214400,
  array['image/jpeg', 'image/png', 'image/webp', 'video/mp4', 'video/webm']
)
on conflict (id) do update
set public = true,
    file_size_limit = 26214400,
    allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp', 'video/mp4', 'video/webm'];

drop policy if exists "JOMI campaign media are public to read" on storage.objects;
create policy "JOMI campaign media are public to read"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'jomi-campaign-media');

drop policy if exists "JOMI admins can upload campaign media" on storage.objects;
create policy "JOMI admins can upload campaign media"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'jomi-campaign-media' and public.is_jomi_admin());

drop policy if exists "JOMI admins can update campaign media" on storage.objects;
create policy "JOMI admins can update campaign media"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'jomi-campaign-media' and public.is_jomi_admin())
  with check (bucket_id = 'jomi-campaign-media' and public.is_jomi_admin());

drop policy if exists "JOMI admins can delete campaign media" on storage.objects;
create policy "JOMI admins can delete campaign media"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'jomi-campaign-media' and public.is_jomi_admin());
