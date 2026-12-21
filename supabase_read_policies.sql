-- Безопасные политики чтения публичного каталога.
-- Добавляет только SELECT policies; ничего не удаляет и не открывает запись.
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname='public' AND tablename='recipes'
      AND policyname='Public can read public recipes'
  ) THEN
    CREATE POLICY "Public can read public recipes"
      ON public.recipes FOR SELECT TO anon, authenticated
      USING (is_public = true);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname='public' AND tablename='recipe_ingredients'
      AND policyname='Public can read ingredients of public recipes'
  ) THEN
    CREATE POLICY "Public can read ingredients of public recipes"
      ON public.recipe_ingredients FOR SELECT TO anon, authenticated
      USING (
        EXISTS (
          SELECT 1 FROM public.recipes r
          WHERE r.id = recipe_ingredients.recipe_id
            AND r.is_public = true
        )
      );
  END IF;
END $$;
