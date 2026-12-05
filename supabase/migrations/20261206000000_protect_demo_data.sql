-- The site is public, so the operational tables get guard rails:
--   * the original demo rows are locked: visitors can edit and delete what they add, not the demo set;
--   * values are bounded so the matcher and the pages always get sane input.

ALTER TABLE public.farm_supply ADD COLUMN IF NOT EXISTS locked boolean NOT NULL DEFAULT false;
ALTER TABLE public.preorders ADD COLUMN IF NOT EXISTS locked boolean NOT NULL DEFAULT false;

ALTER TABLE public.farm_supply
  ADD CONSTRAINT farm_supply_kg_range CHECK (kg > 0 AND kg <= 100000),
  ADD CONSTRAINT farm_supply_window CHECK (available_to >= available_from),
  ADD CONSTRAINT farm_supply_text_len CHECK (
    char_length(farmer_name) <= 80 AND char_length(veg_key) <= 40
    AND char_length(name_zh) <= 40 AND char_length(name_en) <= 60 AND char_length(status) <= 20);

ALTER TABLE public.preorders
  ADD CONSTRAINT preorders_portions_range CHECK (portions > 0 AND portions <= 100000),
  ADD CONSTRAINT preorders_campus_len CHECK (char_length(campus) <= 80);

ALTER TABLE public.join_requests
  ADD CONSTRAINT join_requests_len CHECK (
    char_length(name) BETWEEN 1 AND 100 AND char_length(email) BETWEEN 3 AND 200
    AND char_length(role) <= 40 AND char_length(coalesce(note, '')) <= 2000);

-- New rows from visitors can never arrive pre-locked.
DROP POLICY IF EXISTS "Anyone can log supply" ON public.farm_supply;
CREATE POLICY "Anyone can log supply" ON public.farm_supply FOR INSERT TO anon, authenticated WITH CHECK (NOT locked);
DROP POLICY IF EXISTS "Anyone can log a preorder" ON public.preorders;
CREATE POLICY "Anyone can log a preorder" ON public.preorders FOR INSERT TO anon, authenticated WITH CHECK (NOT locked);

CREATE POLICY "Visitors can edit unlocked supply" ON public.farm_supply FOR UPDATE TO anon, authenticated USING (NOT locked) WITH CHECK (NOT locked);
CREATE POLICY "Visitors can delete unlocked supply" ON public.farm_supply FOR DELETE TO anon, authenticated USING (NOT locked);
CREATE POLICY "Visitors can edit unlocked preorders" ON public.preorders FOR UPDATE TO anon, authenticated USING (NOT locked) WITH CHECK (NOT locked);
CREATE POLICY "Visitors can delete unlocked preorders" ON public.preorders FOR DELETE TO anon, authenticated USING (NOT locked);
