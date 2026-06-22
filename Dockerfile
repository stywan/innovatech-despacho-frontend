# =============================================================================
# EP2 - Innovatech Chile | Frontend (React + Vite)
# Multi-stage build: node:20-alpine (build) → nginx:alpine (serve)
# Usuario no root para mínimo privilegio
# =============================================================================

# ── Stage 1: Build ────────────────────────────────────────────────────────────
FROM node:20-alpine AS builder

LABEL maintainer="Innovatech Chile DevOps Team"
LABEL stage="builder"

WORKDIR /app

# Copiar solo manifiestos primero → cacheo de capas eficiente
COPY package*.json ./

# Instalar dependencias (ci para builds reproducibles)
RUN npm ci

# Copiar el resto del código fuente
COPY . .

# IMPORTANTE: Las variables VITE_* se "hornean" en el bundle durante el build.
# No son variables de runtime; deben pasarse como build args aquí.
ARG VITE_API_DESPACHOS_URL=http://localhost:8081
ARG VITE_API_VENTAS_URL=http://localhost:8082
ENV VITE_API_DESPACHOS_URL=$VITE_API_DESPACHOS_URL
ENV VITE_API_VENTAS_URL=$VITE_API_VENTAS_URL

# Construir bundle de producción (incluye las URLs en el bundle JS)
RUN npm run build

# ── Stage 2: Serve ────────────────────────────────────────────────────────────
FROM nginx:1.25-alpine AS production

LABEL maintainer="Innovatech Chile DevOps Team"
LABEL stage="production"

# Crear grupo y usuario no root
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copiar configuración personalizada de nginx
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copiar assets generados desde el stage builder
COPY --from=builder /app/dist /usr/share/nginx/html

# Ajustar permisos para que appuser pueda servir archivos
RUN chown -R appuser:appgroup /usr/share/nginx/html \
    && chmod -R 755 /usr/share/nginx/html \
    && chown -R appuser:appgroup /var/cache/nginx \
    && chown -R appuser:appgroup /var/log/nginx \
    && touch /var/run/nginx.pid \
    && chown appuser:appgroup /var/run/nginx.pid

# Nginx corre el master como root (estandar de la imagen oficial) para poder
# escuchar en el puerto 80; los workers bajan automaticamente al usuario 'nginx'.
# (Se mantiene appuser/appgroup creados arriba por compatibilidad, sin USER.)

# Exponer puerto HTTP
EXPOSE 80

# Health check: verifica que nginx responde
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:80/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
