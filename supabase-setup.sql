create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 100),
  category text not null,
  price_cop integer check (price_cop is null or price_cop >= 0),
  description text not null check (char_length(description) between 1 and 500),
  image_path text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.products drop constraint if exists products_category_check;
alter table public.products
  add constraint products_category_check
  check (category in (
    'collares', 'anillos', 'aretes', 'topos', 'pulseras',
    'pulseras_tejidas', 'tobilleras', 'balineria', 'otros'
  ));

alter table public.products enable row level security;

drop policy if exists "JOMI products are public to read" on public.products;
create policy "JOMI products are public to read"
  on public.products for select
  to anon, authenticated
  using (is_active = true);

drop policy if exists "JOMI signed-in managers can manage products" on public.products;
create policy "JOMI signed-in managers can manage products"
  on public.products for all
  to authenticated
  using (auth.role() = 'authenticated')
  with check (auth.role() = 'authenticated');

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
  with check (bucket_id = 'jomi-products');

drop policy if exists "JOMI signed-in managers can update product photos" on storage.objects;
create policy "JOMI signed-in managers can update product photos"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'jomi-products')
  with check (bucket_id = 'jomi-products');

drop policy if exists "JOMI signed-in managers can delete product photos" on storage.objects;
create policy "JOMI signed-in managers can delete product photos"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'jomi-products');
