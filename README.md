# Svitlytsya Maystra — Despliegue con Docker Compose

Repositorio de despliegue del proyecto **Svitlytsya Maystra** (Next.js 16 + Supabase).
Contiene la imagen oficial publicada en Docker Hub, el `docker-compose.yaml` y todo
lo necesario para levantar la aplicación con **un solo comando** en cualquier
servidor con Docker instalado.

## Stack desplegado

| Servicio  | Imagen                                    | Puerto host | Descripción                                  |
|-----------|-------------------------------------------|-------------|----------------------------------------------|
| `app`     | `0leksandrt/svitlytsya:v1` (Docker Hub)   | `8080`      | Aplicación Next.js (frontend + API routes)   |
| `db`      | `postgres:16-alpine`                      | `5432`      | Base de datos PostgreSQL                     |
| `adminer` | `adminer:4`                               | `8081`      | UI web para administrar la BD                |

> Imagen publicada: <https://hub.docker.com/r/0leksandrt/svitlytsya>

## Requisitos

- Docker Engine ≥ 20.10
- Docker Compose v2 (`docker compose`) o v1 (`docker-compose`)
- 1 GB de RAM libres

## Despliegue rápido (1 comando)

```bash
git clone https://github.com/0leksandrt/svitlytsya-deploy.git
cd svitlytsya-deploy
cp .env.example .env          # ajusta variables si quieres
docker compose up -d
```

La aplicación quedará disponible en:

- Web: <http://localhost:8080>
- Adminer (BD): <http://localhost:8081>  (servidor: `db`, usuario/pass del `.env`)

Para parar y limpiar:

```bash
docker compose down          # detiene y elimina contenedores
docker compose down -v       # además borra el volumen de datos
```

## Variables de entorno

Todas las variables están documentadas en [`.env.example`](./.env.example).
Las más importantes:

| Variable              | Por defecto   | Descripción                                |
|-----------------------|---------------|--------------------------------------------|
| `DOCKER_HUB_USER`     | `0leksandrt`  | Cuenta de Docker Hub donde está la imagen  |
| `APP_TAG`             | `v1`          | Tag de la imagen a desplegar               |
| `APP_PORT`            | `8080`        | Puerto público del frontend                |
| `POSTGRES_PASSWORD`   | `postgres`    | **Cámbiala** en producción                 |
| `NEXT_PUBLIC_SITE_URL`| `http://localhost:8080` | URL pública del sitio            |

## Backup de base de datos

El servicio `db` monta la carpeta [`backup/`](./backup/) en
`/docker-entrypoint-initdb.d`. Postgres ejecuta automáticamente cualquier
`*.sql` o `*.sh` que encuentre allí **la primera vez** que el volumen está vacío.

Para usar tu propio dump:

```bash
# Generar dump desde una BD existente
pg_dump --no-owner --no-privileges -d miapp > backup/01-init.sql

# Generar dump desde Supabase
supabase db dump --db-url "$SUPABASE_DB_URL" > backup/01-init.sql

# Aplicar el nuevo backup en un compose ya levantado
docker compose down -v && docker compose up -d
```

## Reconstruir y publicar la imagen

Si modificas el código fuente y quieres publicar una nueva versión:

```bash
# Dentro del repo del CÓDIGO FUENTE (no este repo)
docker build -t svitlytsya:v2 .
docker tag svitlytsya:v2 0leksandrt/svitlytsya:v2
docker login
docker push 0leksandrt/svitlytsya:v2

# Después, en este repo, actualiza APP_TAG=v2 en .env y:
docker compose pull && docker compose up -d
```

## Estructura del repositorio

```
.
├── docker-compose.yaml     # Orquestación de los 3 servicios
├── .env.example            # Plantilla de variables de entorno
├── backup/
│   └── 01-init.sql         # Dump SQL que se carga al iniciar la BD
└── README.md               # Este archivo
```

## Solución de problemas

- **`docker compose up -d` falla con "image not found"**: la imagen no está
  pública en Docker Hub o `DOCKER_HUB_USER` está mal escrito en `.env`.
- **La web carga pero no hay datos**: el `01-init.sql` solo se ejecuta cuando
  el volumen está vacío. Ejecuta `docker compose down -v` para resetear.
- **Puerto 8080 ocupado**: cambia `APP_PORT=8090` en `.env` y vuelve a levantar.
- **Logs en vivo**: `docker compose logs -f app`.

## Licencia

MIT
