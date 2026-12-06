-- NexusNote: categorías para el catálogo compartido y alta desde la app.
alter table public.products
  add column if not exists category text not null default 'Alimentos básicos';

drop policy if exists "Authenticated users add products" on public.products;
create policy "Authenticated users add products"
  on public.products for insert to authenticated with check (true);

grant select, insert on public.products to authenticated;

insert into public.products (name, emoji, category) values
  -- Alimentos básicos
  ('Arroz', '🍚', 'Alimentos básicos'),
  ('Pan', '🍞', 'Alimentos básicos'),
  ('Huevos', '🥚', 'Alimentos básicos'),
  ('Avena', '🥣', 'Alimentos básicos'),
  ('Fideos', '🍝', 'Alimentos básicos'),
  ('Lentejas', '🫘', 'Alimentos básicos'),
  ('Fréjol', '🫘', 'Alimentos básicos'),
  ('Harina', '🌾', 'Alimentos básicos'),
  ('Sal', '🧂', 'Alimentos básicos'),
  ('Azúcar', '🧂', 'Alimentos básicos'),
  ('Aceite', '🫗', 'Alimentos básicos'),
  -- Frutas y verduras
  ('Manzanas', '🍎', 'Frutas y verduras'),
  ('Bananas', '🍌', 'Frutas y verduras'),
  ('Tomates', '🍅', 'Frutas y verduras'),
  ('Papas', '🥔', 'Frutas y verduras'),
  ('Cebollas', '🧅', 'Frutas y verduras'),
  ('Zanahorias', '🥕', 'Frutas y verduras'),
  ('Lechuga', '🥬', 'Frutas y verduras'),
  ('Limones', '🍋', 'Frutas y verduras'),
  ('Naranjas', '🍊', 'Frutas y verduras'),
  ('Ajo', '🧄', 'Frutas y verduras'),
  -- Lácteos y carnes
  ('Leche', '🥛', 'Lácteos y carnes'),
  ('Queso', '🧀', 'Lácteos y carnes'),
  ('Mantequilla', '🧈', 'Lácteos y carnes'),
  ('Yogur', '🥛', 'Lácteos y carnes'),
  ('Pollo', '🍗', 'Lácteos y carnes'),
  ('Carne', '🥩', 'Lácteos y carnes'),
  ('Atún', '🐟', 'Lácteos y carnes'),
  -- Bebidas
  ('Agua', '💧', 'Bebidas'),
  ('Café', '☕', 'Bebidas')
on conflict (name) do update
set emoji = excluded.emoji,
    category = excluded.category;