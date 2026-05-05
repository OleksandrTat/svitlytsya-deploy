-- ============================================================
--  Supabase compatibility shim
-- ============================================================
-- Postgres ejecuta los archivos de /docker-entrypoint-initdb.d
-- en orden alfabético. Este (00-) corre ANTES del dump (01-)
-- y crea un esquema `auth` mínimo para que las FK, triggers
-- y políticas que referencian Supabase no fallen.
-- ============================================================

-- gen_random_uuid() ya está en pg_catalog desde Postgres 13, no hace falta
-- crear extensiones ni tocar el esquema public (lo crea el dump).

-- Esquema auth de Supabase (stub mínimo)
CREATE SCHEMA IF NOT EXISTS auth;

CREATE TABLE IF NOT EXISTS auth.users (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    email       text UNIQUE,
    created_at  timestamptz NOT NULL DEFAULT now()
);

-- Funciones que Supabase expone y que el dump usa en triggers/policies.
-- En el contenedor local devuelven NULL/'anon' (no hay sesión).
CREATE OR REPLACE FUNCTION auth.uid() RETURNS uuid
    LANGUAGE sql STABLE
    AS $$ SELECT NULL::uuid $$;

CREATE OR REPLACE FUNCTION auth.role() RETURNS text
    LANGUAGE sql STABLE
    AS $$ SELECT 'anon'::text $$;

CREATE OR REPLACE FUNCTION auth.email() RETURNS text
    LANGUAGE sql STABLE
    AS $$ SELECT NULL::text $$;

CREATE OR REPLACE FUNCTION auth.jwt() RETURNS jsonb
    LANGUAGE sql STABLE
    AS $$ SELECT '{}'::jsonb $$;

-- Roles/usuarios que el dump puede mencionar en GRANTs.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
        CREATE ROLE anon NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
        CREATE ROLE authenticated NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'service_role') THEN
        CREATE ROLE service_role NOLOGIN BYPASSRLS;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticator') THEN
        CREATE ROLE authenticator NOINHERIT LOGIN;
    END IF;
END
$$;

GRANT USAGE ON SCHEMA auth TO anon, authenticated, service_role;
