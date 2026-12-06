-- NexusNote: listas por usuario, catálogo compartido y transacciones remotas.
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  emoji text not null default '🛒',
  category text not null default 'Alimentos básicos',
  created_at timestamptz not null default now()
);
alter table public.products
  add column if not exists category text not null default 'Alimentos básicos';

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
create policy "Authenticated users read products"
  on public.products for select to authenticated using (true);
create policy "Authenticated users add products"
  on public.products for insert to authenticated with check (true);
create policy "Owners manage their lists" on public.shopping_lists for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "Owners manage items in their lists" on public.shopping_list_items for all to authenticated
 using (exists (select 1 from public.shopping_lists l where l.id = list_id and l.owner_id = auth.uid()))
 with check (exists (select 1 from public.shopping_lists l where l.id = list_id and l.owner_id = auth.uid()));
grant select, insert on public.products to authenticated;
grant select, insert, update, delete on public.shopping_lists, public.shopping_list_items to authenticated;
insert into public.products (name, emoji, category) values
 -- Alimentos básicos
 ('Arroz', '🍚', 'Alimentos básicos'), ('Pan', '🍞', 'Alimentos básicos'),
 ('Huevos', '🥚', 'Alimentos básicos'), ('Avena', '🥣', 'Alimentos básicos'),
 ('Fideos', '🍝', 'Alimentos básicos'), ('Lentejas', '🫘', 'Alimentos básicos'),
 ('Fréjol', '🫘', 'Alimentos básicos'), ('Harina', '🌾', 'Alimentos básicos'),
 ('Sal', '🧂', 'Alimentos básicos'), ('Azúcar', '🧂', 'Alimentos básicos'),
 ('Aceite', '🫗', 'Alimentos básicos'),
 -- Frutas y verduras
 ('Manzanas', '🍎', 'Frutas y verduras'), ('Bananas', '🍌', 'Frutas y verduras'),
 ('Tomates', '🍅', 'Frutas y verduras'), ('Papas', '🥔', 'Frutas y verduras'),
 ('Cebollas', '🧅', 'Frutas y verduras'), ('Zanahorias', '🥕', 'Frutas y verduras'),
 ('Lechuga', '🥬', 'Frutas y verduras'), ('Limones', '🍋', 'Frutas y verduras'),
 ('Naranjas', '🍊', 'Frutas y verduras'), ('Ajo', '🧄', 'Frutas y verduras'),
 -- Lácteos y carnes
 ('Leche', '🥛', 'Lácteos y carnes'), ('Queso', '🧀', 'Lácteos y carnes'),
 ('Mantequilla', '🧈', 'Lácteos y carnes'), ('Yogur', '🥛', 'Lácteos y carnes'),
 ('Pollo', '🍗', 'Lácteos y carnes'), ('Carne', '🥩', 'Lácteos y carnes'),
 ('Atún', '🐟', 'Lácteos y carnes'),
 -- Bebidas
 ('Agua', '💧', 'Bebidas'), ('Café', '☕', 'Bebidas')
on conflict (name) do update
set emoji = excluded.emoji, category = excluded.category;
