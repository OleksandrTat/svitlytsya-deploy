# syntax=docker/dockerfile:1.7

# ---------- Etapa 1: deps ----------
# Instalamos dependencias en una imagen ligera, separada para
# aprovechar la cache de Docker (solo se reinstalan si cambia package*.json).
FROM node:20-alpine AS deps
RUN apk add --no-cache libc6-compat
WORKDIR /app

COPY package.json package-lock.json ./
COPY scripts ./scripts
# Usamos `npm install` (no `npm ci`) porque algunos paquetes con peer-deps
# de React 19 desincronizan el lockfile entre plataformas. `--legacy-peer-deps`
# evita errores de peer dependencies sin alterar la app.
RUN npm install --no-audit --no-fund --legacy-peer-deps

# ---------- Etapa 2: builder ----------
# Compilamos la aplicación Next.js para producción.
FROM node:20-alpine AS builder
RUN apk add --no-cache libc6-compat
WORKDIR /app

ENV NEXT_TELEMETRY_DISABLED=1
ENV NODE_ENV=production

COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Variables públicas necesarias en build-time (Next.js inlinea NEXT_PUBLIC_*).
# Se reemplazan en runtime mediante docker-compose.
ARG NEXT_PUBLIC_SUPABASE_URL=https://placeholder.supabase.co
ARG NEXT_PUBLIC_SUPABASE_ANON_KEY=placeholder
ARG NEXT_PUBLIC_SITE_URL=http://localhost:3000
ARG NEXT_PUBLIC_TURNSTILE_SITE_KEY=0x0000000000000000000000
ENV NEXT_PUBLIC_SUPABASE_URL=$NEXT_PUBLIC_SUPABASE_URL
ENV NEXT_PUBLIC_SUPABASE_ANON_KEY=$NEXT_PUBLIC_SUPABASE_ANON_KEY
ENV NEXT_PUBLIC_SITE_URL=$NEXT_PUBLIC_SITE_URL
ENV NEXT_PUBLIC_TURNSTILE_SITE_KEY=$NEXT_PUBLIC_TURNSTILE_SITE_KEY

RUN npm run build

# ---------- Etapa 3: runner ----------
# Imagen final mínima, solo con artefactos de producción.
FROM node:20-alpine AS runner
RUN apk add --no-cache libc6-compat
WORKDIR /app

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=3000
ENV HOSTNAME=0.0.0.0

# Usuario no-root por seguridad
RUN addgroup -S nodejs && adduser -S nextjs -G nodejs

COPY --from=builder --chown=nextjs:nodejs /app/.next ./.next
COPY --from=builder --chown=nextjs:nodejs /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/node_modules ./node_modules
COPY --from=builder --chown=nextjs:nodejs /app/package.json ./package.json
COPY --from=builder --chown=nextjs:nodejs /app/next.config.ts ./next.config.ts
COPY --from=builder --chown=nextjs:nodejs /app/messages ./messages
COPY --from=builder --chown=nextjs:nodejs /app/src/i18n ./src/i18n

USER nextjs

EXPOSE 3000

CMD ["npm", "run", "start"]
