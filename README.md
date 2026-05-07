# Innovatech Chile – Frontend (React + Vite)

Aplicación frontend contenedorizada de Innovatech Chile. Desplegada en una instancia EC2 en **subred pública** de AWS, accesible desde internet.

---

## Tecnologías

| Componente | Versión |
|---|---|
| React | 18+ |
| Vite | 5+ |
| Node.js (build) | 20 Alpine |
| nginx (serve) | 1.25 Alpine |

---

## Estructura relevante

```
frontend/
├── Dockerfile                    # Multi-stage: build (node) + serve (nginx)
├── nginx.conf                    # Configuración nginx para SPA React
├── docker-compose.yml            # Stack local completo
├── .env.example                  # Variables de entorno requeridas
└── .github/
    └── workflows/
        └── deploy.yml            # Pipeline CI/CD GitHub Actions
```

---

## Ejecutar localmente con Docker

### 1. Clonar y configurar variables

```bash
git clone https://github.com/TU_USUARIO/frontend.git
cd frontend
cp .env.example .env
# Editar .env con tus valores reales
```

### 2. Construir y levantar el contenedor

```bash
# Construir imagen y levantar
docker compose up -d --build

# Verificar que el contenedor está corriendo
docker ps

# Ver logs
docker compose logs -f frontend
```

### 3. Acceder a la aplicación

```
http://localhost:80
```

### 4. Detener

```bash
docker compose down
```

---

## Pipeline CI/CD (GitHub Actions)

El pipeline se activa automáticamente al hacer **push a la rama `deploy`**.

### Flujo

```
push a rama deploy
       │
       ▼
┌─────────────────────────────┐
│  Job 1: build-and-push      │
│  • Checkout código          │
│  • Docker Buildx            │
│  • Login Docker Hub         │
│  • docker build --target    │
│    production               │
│  • docker push (sha + latest│
└────────────┬────────────────┘
             │ éxito
             ▼
┌─────────────────────────────┐
│  Job 2: deploy              │
│  • SSH a EC2 frontend       │
│  • docker pull              │
│  • docker stop/rm antiguo   │
│  • docker run nuevo         │
│  • docker image prune       │
└─────────────────────────────┘
```

### GitHub Secrets requeridos

Configurar en: `Settings → Secrets and variables → Actions`

| Secret | Descripción |
|---|---|
| `DOCKERHUB_USERNAME` | Usuario de Docker Hub |
| `DOCKERHUB_TOKEN` | Access token de Docker Hub (no la contraseña) |
| `EC2_FRONTEND_HOST` | IP pública de la instancia EC2 frontend |
| `EC2_USER` | Usuario SSH de la EC2 (ej: `ec2-user` o `ubuntu`) |
| `EC2_SSH_KEY` | Contenido de la clave privada `.pem` de AWS |
| `VITE_API_URL` | URL del backend (IP privada de EC2 backend + puerto) |

### Activar despliegue

```bash
git checkout deploy  # o crear la rama si no existe
git push origin deploy
```

---

## Despliegue manual en EC2

Si necesitas desplegar manualmente en la instancia EC2 frontend:

```bash
# En la EC2 frontend
docker pull TUUSUARIO/innovatech-frontend:latest
docker stop innovatech-frontend || true
docker rm innovatech-frontend || true
docker run -d \
  --name innovatech-frontend \
  --restart unless-stopped \
  -p 80:80 \
  -e VITE_API_URL=http://<IP_PRIVADA_BACKEND>:8080 \
  TUUSUARIO/innovatech-frontend:latest
```

---

## Arquitectura AWS

```
Internet
    │
    ▼
[Security Group Frontend]
 Puerto 80 abierto (0.0.0.0/0)
    │
    ▼
[EC2 Frontend – Subred Pública]
 Contenedor nginx (puerto 80)
    │
    │ HTTP → Puerto 8080
    ▼
[EC2 Backend – Subred Privada]
 Solo accesible desde SG Frontend
```

---

## Buenas prácticas aplicadas (DevOps)

- **Multi-stage build**: imagen final liviana (solo nginx + assets estáticos)
- **Usuario no root**: el contenedor corre como `appuser`, no como root
- **Layer caching**: se copia `package*.json` antes que el código fuente
- **Health check**: nginx responde en `/` para verificar disponibilidad
- **Secrets en GitHub Actions**: ninguna credencial hardcodeada en el código
- **Rama deploy**: el pipeline solo se activa en commits a `deploy`, no en `main`
