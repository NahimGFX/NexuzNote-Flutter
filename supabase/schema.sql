-- NexusNote: listas por usuario, catálogo compartido y transacciones remotas.
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  emoji text not null default '🛒',
  created_at timestamptz not null default now()
);
create table if not exists public.shopping_lists (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 80),
  icon text not null default '🛒',
  created_at timestamptz not null default now()
);
create table if not exists public.shopping_list_items (
  id uuid primary key default gen_random_uuid(),
  list_id uuid not null references public.shopping_lists(id) on delete cascade,
  product_id uuid not null references public.products(id),
  quantity integer not null default 1 check (quantity > 0),
  is_purchased boolean not null default false,
  created_at timestamptz not null default now(),
  unique (list_id, product_id)
);
alter table public.products enable row level security;
alter table public.shopping_lists enable row level security;
alter table public.shopping_list_items enable row level security;
create policy "Authenticated users read products" on public.products for select to authenticated using (true);
create policy "Owners manage their lists" on public.shopping_lists for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "Owners manage items in their lists" on public.shopping_list_items for all to authenticated
 using (exists (select 1 from public.shopping_lists l where l.id = list_id and l.owner_id = auth.uid()))
 with check (exists (select 1 from public.shopping_lists l where l.id = list_id and l.owner_id = auth.uid()));
grant select on public.products to authenticated;
grant select, insert, update, delete on public.shopping_lists, public.shopping_list_items to authenticated;
insert into public.products (name, emoji) values
 ('Leche','🥛'), ('Pan','🍞'), ('Manzanas','🍎'), ('Huevos','🥚'), ('Arroz','🍚'), ('Tomates','🍅')
on conflict (name) do nothing;
