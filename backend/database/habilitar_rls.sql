-- =========================================================
-- Activa Row Level Security (RLS) en todas las tablas de public.
--
-- Por que: Supabase publica automaticamente las tablas de "public"
-- en su API REST (Data API). Sin RLS, cualquiera con la "anon key"
-- podria leer tablas como usuarios (correos, hashes de contrasena).
--
-- La app NO se ve afectada: el backend se conecta como el rol
-- "postgres", que tiene BYPASSRLS y por lo tanto ignora RLS.
--
-- Al no crear politicas, la Data API queda sin acceso a estas tablas.
-- Ejecutar despues de restaurar la base y cada vez que se creen tablas.
-- =========================================================

DO $$
DECLARE
  t text;
BEGIN
  FOR t IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
  END LOOP;
END
$$;

-- Verificacion: debe listar todas las tablas con rowsecurity = true
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;
