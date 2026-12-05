-- Base schema for Mangshi. Earlier this lived only in the hosted database; it is
-- captured here so a fresh Supabase project can be rebuilt from migrations alone.

CREATE TABLE IF NOT EXISTS public.recipes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name_zh text NOT NULL,
  name_en text NOT NULL,
  prep_min integer NOT NULL DEFAULT 0,
  cook_min integer NOT NULL DEFAULT 0,
  cost_ntd numeric NOT NULL DEFAULT 0,
  kcal integer NOT NULL DEFAULT 0,
  vegetarian boolean NOT NULL DEFAULT false,
  allergens text[] NOT NULL DEFAULT '{}',
  max_batch integer NOT NULL DEFAULT 0,
  note_zh text,
  note_en text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.recipe_ingredients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  recipe_id uuid NOT NULL REFERENCES public.recipes(id) ON DELETE CASCADE,
  veg_key text NOT NULL,
  name_zh text NOT NULL,
  name_en text NOT NULL,
  kg_per_100 numeric NOT NULL,
  is_core boolean NOT NULL DEFAULT false
);
CREATE INDEX IF NOT EXISTS recipe_ingredients_recipe_id_idx ON public.recipe_ingredients(recipe_id);

CREATE TABLE IF NOT EXISTS public.seasonal_surplus (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  month integer NOT NULL CHECK (month BETWEEN 1 AND 12),
  veg_key text NOT NULL,
  name_zh text NOT NULL,
  name_en text NOT NULL,
  typical_surplus_kg numeric NOT NULL,
  severity text NOT NULL DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high')),
  note_zh text,
  note_en text
);

CREATE TABLE IF NOT EXISTS public.farm_supply (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  farmer_name text NOT NULL DEFAULT '',
  veg_key text NOT NULL,
  name_zh text NOT NULL,
  name_en text NOT NULL,
  kg numeric NOT NULL,
  available_from date NOT NULL DEFAULT current_date,
  available_to date NOT NULL DEFAULT current_date,
  status text NOT NULL DEFAULT 'available',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.preorders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_date date NOT NULL DEFAULT current_date,
  campus text NOT NULL DEFAULT '',
  portions integer NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Scaffolded for a future shared kitchen plan; nothing writes to these yet.
CREATE TABLE IF NOT EXISTS public.production_plans (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  plan_date date NOT NULL DEFAULT current_date,
  kg_available numeric NOT NULL DEFAULT 0,
  kg_used numeric NOT NULL DEFAULT 0,
  total_meals integer NOT NULL DEFAULT 0,
  utilization numeric NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.plan_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  plan_id uuid NOT NULL REFERENCES public.production_plans(id) ON DELETE CASCADE,
  recipe_id uuid NOT NULL REFERENCES public.recipes(id),
  portions integer NOT NULL,
  kg_used numeric NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS plan_items_plan_id_idx ON public.plan_items(plan_id);
CREATE INDEX IF NOT EXISTS plan_items_recipe_id_idx ON public.plan_items(recipe_id);

-- Row Level Security: reference data is read-only to the public.
ALTER TABLE public.recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipe_ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.seasonal_surplus ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.farm_supply ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.preorders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.production_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.plan_items ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Recipes are public" ON public.recipes FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Recipe ingredients are public" ON public.recipe_ingredients FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Seasonal surplus is public" ON public.seasonal_surplus FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Production plans are public" ON public.production_plans FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Plan items are public" ON public.plan_items FOR SELECT TO anon, authenticated USING (true);

-- Supply and preorders are the operational log the /system pages read and write.
CREATE POLICY "Supply is public" ON public.farm_supply FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Anyone can log supply" ON public.farm_supply FOR INSERT TO anon, authenticated WITH CHECK (true);
CREATE POLICY "Preorders are public" ON public.preorders FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Anyone can log a preorder" ON public.preorders FOR INSERT TO anon, authenticated WITH CHECK (true);
