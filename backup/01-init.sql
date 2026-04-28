-- ============================================================
--  Backup / inicialización de la base de datos Svitlytsya
-- ============================================================
-- Postgres ejecuta automáticamente cualquier *.sql o *.sh
-- colocado en /docker-entrypoint-initdb.d cuando el volumen
-- de datos está vacío (primer arranque del contenedor).
--
-- Sustituye este archivo por el dump real generado con:
--    pg_dump --no-owner --no-privileges -d <db> > backup/01-init.sql
-- o desde Supabase:
--    supabase db dump --db-url "$SUPABASE_DB_URL" > backup/01-init.sql
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Tabla mínima de demostración para verificar que el backup
-- se carga correctamente al arrancar el compose.
CREATE TABLE IF NOT EXISTS public.deploy_check (
    id          uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
    booted_at   timestamptz NOT NULL DEFAULT now(),
    note        text NOT NULL
);

INSERT INTO public.deploy_check (note)
VALUES ('docker-compose up -d ejecutado correctamente');
