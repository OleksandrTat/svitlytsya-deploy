# Svitlytsya Maystra — Despliegue con Docker Compose

Repositorio de despliegue del proyecto **Svitlytsya Maystra** (Next.js 16 + Supabase).
Contiene la imagen oficial publicada en Docker Hub, el `docker-compose.yaml` y un dump
de PostgreSQL listo para cargar — todo lo necesario para levantar la aplicación con
**un solo comando** en cualquier servidor con Docker instalado.

## Stack desplegado

| Servicio  | Imagen                                    | Puerto host | Descripción                                  |
|-----------|-------------------------------------------|-------------|----------------------------------------------|
| `app`     | `0leksandrt/svitlytsya:v2` (Docker Hub)   | `8080`      | Aplicación Next.js (frontend + API routes)   |
| `db`      | `postgres:17-alpine`                      | `5432`      | PostgreSQL con dump precargado               |
| `adminer` | `adminer:4`                               | `8081`      | UI web para inspeccionar la BD               |

> Imagen publicada: <https://hub.docker.com/r/0leksandrt/svitlytsya>

## Requisitos

- Docker Engine ≥ 20.10
- Docker Compose v2 (`docker compose`)
- 1 GB de RAM libres

## Despliegue rápido — un solo comando

```bash
git clone https://github.com/OleksandrTat/svitlytsya-deploy.git
cd svitlytsya-deploy
cp .env.example .env
docker compose up -d
```

La aplicación quedará disponible en:

- Web: <http://localhost:8080> (redirige a `/uk` automáticamente)
- Adminer: <http://localhost:8081>
  - Sistema: `PostgreSQL`
  - Servidor: `db`
  - Usuario: `postgres`
  - Contraseña: la que pongas en `.env` (`POSTGRES_PASSWORD`)
  - Base de datos: `svitlytsya`

Para parar y limpiar:

```bash
docker compose down          # detiene y elimina contenedores
docker compose down -v       # además borra el volumen de datos (resetea la BD)
```

## Qué contiene la base de datos

El dump (`backup/01-init.sql`) se carga **automáticamente** la primera vez
que el contenedor `db` arranca. Trae datos reales del proyecto **anonimizados**:

- 11 servicios, 10 productos, 8 posts de blog, 28 FAQs
- 9 testimonios, 4 categorías de productos, 8 categorías de blog
- 16 inquiries y 2 órdenes de ejemplo
- 298 entradas de audit log
- 1 usuario **admin** preconfigurado:
  - Email: `admin@svitlytsya.local`
  - UUID: `00000000-0000-0000-0000-00000000a001`
  - `account_types = {admin}`

> Los emails y teléfonos reales fueron reemplazados por `userN@example.com`
> y `+380670000XXX` mediante [`scripts/anonymize-dump.py`](./scripts/anonymize-dump.py).

## Variables de entorno

Todas las variables están documentadas en [`.env.example`](./.env.example).

| Variable                       | Por defecto                       | Descripción                                |
|--------------------------------|-----------------------------------|--------------------------------------------|
| `DOCKER_HUB_USER`              | `0leksandrt`                      | Cuenta de Docker Hub donde está la imagen  |
| `APP_TAG`                      | `v2`                              | Tag de la imagen a desplegar               |
| `APP_PORT`                     | `8080`                            | Puerto público del frontend                |
| `ADMINER_PORT`                 | `8081`                            | Puerto público de Adminer                  |
| `POSTGRES_PASSWORD`            | `cambia-esta-clave`               | **Cámbiala** en producción                 |
| `NEXT_PUBLIC_SUPABASE_URL`     | URL pública del Supabase          | La app la consume en el navegador          |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY`| Clave anónima de Supabase         | Pública por diseño (firmada por Supabase)  |
| `NEXT_PUBLIC_SITE_URL`         | `http://localhost:8080`           | URL canónica del sitio                     |

## Estructura del repositorio

```
.
├── Dockerfile              # Multi-stage build de la imagen Next.js
├── .dockerignore
├── docker-compose.yaml     # Orquesta app + db + adminer
├── .env.example            # Plantilla de variables de entorno
├── backup/
│   ├── 00-supabase-compat.sql  # Stub del esquema auth de Supabase
│   └── 01-init.sql             # Dump completo (datos anonimizados)
├── scripts/
│   └── anonymize-dump.py   # Script reproducible que generó el dump anónimo
└── README.md
```

## Reconstruir la imagen

Si modificas el código fuente del proyecto y quieres publicar nueva versión:

```bash
# En el repo del CÓDIGO FUENTE (no este repo)
docker build \
  --build-arg NEXT_PUBLIC_SUPABASE_URL="https://xxx.supabase.co" \
  --build-arg NEXT_PUBLIC_SUPABASE_ANON_KEY="eyJ..." \
  -t 0leksandrt/svitlytsya:v3 .

docker login
docker push 0leksandrt/svitlytsya:v3

# Aquí, actualiza APP_TAG=v3 en .env y:
docker compose pull && docker compose up -d
```

## Solución de problemas

| Síntoma | Causa probable / Solución |
|---|---|
| `image not found` al hacer `up -d` | `DOCKER_HUB_USER` o `APP_TAG` mal en `.env`. |
| La BD arranca pero no tiene datos | El init solo corre con volumen vacío: `docker compose down -v && docker compose up -d`. |
| Puerto 8080 ocupado | Cambia `APP_PORT=8090` en `.env`. |
| Quiero ver logs | `docker compose logs -f app` (o `db`, `adminer`). |
| El admin panel pide login y no entra | El admin se valida contra Supabase Auth (cloud), no contra la BD local — esto es esperado. |

## Licencia

MIT
