# Servidor de Aplicaciones Web — Mikel Arroyo

Servidor de despliegue de aplicaciones dockerizadas con proxy inverso, HTTPS y monitorización.

- **Servidor:** `servidorgp.somosdelprieto.com` (IP local: `192.168.5.46`)
- **Acceso SSH:** `ssh -p 2246 mikel@www.servidorgp.somosdelprieto.com` (externo) o `ssh mikel@192.168.5.46` (red aula)

---

## Servicios de plataforma

| Servicio | URL |
|----------|-----|
| Grafana | https://grafana-mikel.servidorgp.somosdelprieto.com |
| Prometheus | https://prometheus-mikel.servidorgp.somosdelprieto.com |
| Portainer | https://portainer-mikel.servidorgp.somosdelprieto.com |

---

## Requisitos de red

- Conectividad con la red del aula (`192.168.5.0/24`)
- El servidor debe estar encendido y con Docker corriendo
- El proxy inverso escucha en los puertos 80 y 443 de la VM

---

## Crear un usuario de despliegue

```bash
sudo bash ~/scripts/create-deploy-user.sh <nombre_usuario>
sudo passwd <nombre_usuario>
```

Esto crea el usuario, lo añade al grupo `docker` y genera `~/apps/`.

---

## Desplegar una aplicación

### 1. Preparar la app localmente

Crear una carpeta con un `docker-compose.yml` y un `.env`:

```yaml
# docker-compose.yml
services:
  miapp:
    image: <imagen>
    environment:
      - VIRTUAL_HOST=miapp-mikel.servidorgp.somosdelprieto.com
      - VIRTUAL_PORT=<puerto_interno>
    networks:
      - proxy_net

networks:
  proxy_net:
    external: true
```

```env
# .env
STUDENT_NAME=mikel
BASE_DOMAIN=servidorgp.somosdelprieto.com
```

### 2. Copiar al servidor

```bash
scp -P 22 -r ./miapp deploy-mikel@192.168.5.46:~/apps/miapp
```

### 3. Desplegar

```bash
ssh -p 22 deploy-mikel@192.168.5.46
cd ~/apps/miapp
docker compose up -d
```

### 4. Verificar

La app queda accesible en:
```
https://miapp-mikel.servidorgp.somosdelprieto.com
```

---

## Convención de dominios

```
<app>-mikel.servidorgp.somosdelprieto.com
```

Ejemplos: `whoami-mikel`, `web-mikel`, `api-mikel`

---

## Parar / actualizar / borrar una app

```bash
# Parar sin borrar
docker compose stop

# Parar y borrar contenedores
docker compose down

# Actualizar imagen y reiniciar
docker compose pull && docker compose up -d

# Borrar incluyendo volúmenes
docker compose down -v
```

---

## Añadir un dominio

Solo hay que poner `VIRTUAL_HOST=<app>-mikel.servidorgp.somosdelprieto.com` en el `docker-compose.yml` de la app. El proxy inverso lo detecta automáticamente. No se toca ninguna configuración global.

---

## Comprobar métricas

1. Acceder a https://grafana-mikel.servidorgp.somosdelprieto.com
2. Usuario: `admin`
3. Dashboard: **Node Exporter Full** — muestra CPU, RAM, disco y red del servidor

Para ver el estado de los targets en Prometheus:
```
https://prometheus-mikel.servidorgp.somosdelprieto.com/targets
```

---

## Mantenimiento básico

```bash
# Ver todos los contenedores
docker ps -a

# Ver logs de un contenedor
docker logs <nombre> --tail 50 -f

# Ver redes
docker network ls

# Ver volúmenes
docker volume ls

# Reiniciar el stack de plataforma
cd ~/plataforma && docker compose restart

# Ver uso de recursos
docker stats
```

---

## Arquitectura

```
Internet / Red aula
        │
  80 / 443 (openresty del instituto — gestiona SSL)
        │
   nginx-proxy  ←── detecta VIRTUAL_HOST automáticamente
        │
   proxy_net (red Docker attachable)
   ┌────┴──────────────────────────┐
   │                               │
portainer   grafana/prometheus   apps de usuarios
                │
          monitoring_net (red interna)
                │
         node-exporter / nginx-exporter
```

**Redes:**
- `proxy_net` — red externa, attachable. Todo contenedor con `VIRTUAL_HOST` debe estar aquí.
- `monitoring_net` — red interna (`internal: true`). Solo Prometheus y sus exporters.
