#!/bin/bash
# ============================================================================
# Script: activar_ssl.sh
# Descripción: Activa SSL para WordPress usando el Caddy existente del n8n
# Prerequisitos: 
#   - Docker con WordPress corriendo (wordpress_app)
#   - Caddy corriendo (n8n-docker-caddy-1) en puertos 80/443
#   - Dominio: n8n-carlos-proyecto.eastus2.cloudapp.azure.com
# ============================================================================

set -e

# ===================== CONFIGURACIÓN =====================
DOMINIO="n8n-carlos-proyecto.eastus2.cloudapp.azure.com"
WORDPRESS_CONTAINER="wordpress_app"
CADDY_CONTAINER="n8n-docker-caddy-1"
CADDY_NETWORK=""  # Se detectará automáticamente

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # Sin color

echo -e "${BLUE}============================================${NC}"
echo -e "${BLUE}   Activando SSL para WordPress con Caddy   ${NC}"
echo -e "${BLUE}============================================${NC}"
echo ""

# ===================== PASO 1: Detectar la red de Caddy =====================
echo -e "${YELLOW}[1/6] Detectando la red de Caddy...${NC}"

# Obtener la red del contenedor Caddy (excluyendo 'bridge' y 'host')
CADDY_NETWORK=$(sudo docker inspect "$CADDY_CONTAINER" --format='{{range $key, $value := .NetworkSettings.Networks}}{{$key}} {{end}}' | tr ' ' '\n' | grep -v '^$' | grep -v 'bridge' | head -1)

if [ -z "$CADDY_NETWORK" ]; then
    # Si no encontramos red custom, buscamos cualquier red
    CADDY_NETWORK=$(sudo docker inspect "$CADDY_CONTAINER" --format='{{range $key, $value := .NetworkSettings.Networks}}{{$key}} {{end}}' | tr ' ' '\n' | grep -v '^$' | head -1)
fi

echo -e "${GREEN}  ✓ Red de Caddy detectada: ${CADDY_NETWORK}${NC}"

# ===================== PASO 2: Conectar WordPress a la red de Caddy =====================
echo -e "${YELLOW}[2/6] Conectando WordPress a la red de Caddy...${NC}"

# Verificar si ya está conectado
if sudo docker inspect "$WORDPRESS_CONTAINER" --format='{{range $key, $value := .NetworkSettings.Networks}}{{$key}} {{end}}' | grep -q "$CADDY_NETWORK"; then
    echo -e "${GREEN}  ✓ WordPress ya está conectado a la red ${CADDY_NETWORK}${NC}"
else
    sudo docker network connect "$CADDY_NETWORK" "$WORDPRESS_CONTAINER"
    echo -e "${GREEN}  ✓ WordPress conectado a la red ${CADDY_NETWORK}${NC}"
fi

# ===================== PASO 3: Encontrar y respaldar el Caddyfile =====================
echo -e "${YELLOW}[3/6] Buscando y respaldando el Caddyfile...${NC}"

# Buscar el Caddyfile en ubicaciones comunes
CADDYFILE_PATH=""
POSSIBLE_PATHS=(
    "/home/Admin2025/n8n-docker/caddy/Caddyfile"
    "/home/Admin2025/n8n/caddy/Caddyfile"
    "/home/azureuser/n8n-docker/caddy/Caddyfile"
    "/home/azureuser/n8n/caddy/Caddyfile"
    "$HOME/n8n-docker/caddy/Caddyfile"
    "$HOME/n8n/caddy/Caddyfile"
)

for path in "${POSSIBLE_PATHS[@]}"; do
    if [ -f "$path" ]; then
        CADDYFILE_PATH="$path"
        break
    fi
done

# Si no encontramos, intentamos extraerlo del contenedor
if [ -z "$CADDYFILE_PATH" ]; then
    echo -e "${YELLOW}  ⚠ No se encontró Caddyfile local. Buscando en el contenedor...${NC}"
    
    # Intentar encontrar el volumen montado del Caddyfile
    CADDYFILE_MOUNT=$(sudo docker inspect "$CADDY_CONTAINER" --format='{{range .Mounts}}{{if eq .Type "bind"}}{{.Source}}:{{.Destination}} {{end}}{{end}}' | tr ' ' '\n' | grep -i caddy | head -1)
    
    if [ -n "$CADDYFILE_MOUNT" ]; then
        CADDYFILE_PATH=$(echo "$CADDYFILE_MOUNT" | cut -d: -f1)
        echo -e "${GREEN}  ✓ Caddyfile encontrado vía mount: ${CADDYFILE_PATH}${NC}"
    else
        # Buscar en todo el sistema
        CADDYFILE_PATH=$(sudo find /home -name "Caddyfile" -type f 2>/dev/null | head -1)
        if [ -z "$CADDYFILE_PATH" ]; then
            CADDYFILE_PATH=$(sudo find / -name "Caddyfile" -type f -not -path "/proc/*" -not -path "/sys/*" 2>/dev/null | head -1)
        fi
    fi
fi

if [ -z "$CADDYFILE_PATH" ]; then
    echo -e "${RED}  ✗ ERROR: No se pudo encontrar el Caddyfile${NC}"
    echo -e "${YELLOW}  Por favor, indica la ruta del Caddyfile manualmente:${NC}"
    echo -e "${YELLOW}  Edita este script y establece CADDYFILE_PATH${NC}"
    exit 1
fi

echo -e "${GREEN}  ✓ Caddyfile encontrado: ${CADDYFILE_PATH}${NC}"

# Respaldar
BACKUP_FILE="${CADDYFILE_PATH}.backup.$(date +%Y%m%d_%H%M%S)"
sudo cp "$CADDYFILE_PATH" "$BACKUP_FILE"
echo -e "${GREEN}  ✓ Backup creado: ${BACKUP_FILE}${NC}"

# ===================== PASO 4: Mostrar Caddyfile actual y actualizar =====================
echo -e "${YELLOW}[4/6] Actualizando Caddyfile...${NC}"

echo -e "${BLUE}  Caddyfile actual:${NC}"
echo "  ─────────────────────────"
cat "$CADDYFILE_PATH" | sed 's/^/  /'
echo "  ─────────────────────────"

# Verificar si ya tiene configuración de WordPress
if grep -q "wordpress" "$CADDYFILE_PATH" 2>/dev/null || grep -q "8081" "$CADDYFILE_PATH" 2>/dev/null; then
    echo -e "${YELLOW}  ⚠ Parece que ya hay una configuración para WordPress en el Caddyfile${NC}"
    echo -e "${YELLOW}  Se sobreescribirá con la nueva configuración${NC}"
fi

# Crear el nuevo Caddyfile que incluye n8n Y WordPress
# Primero, verificar el contenido actual para n8n
N8N_SUBDOMAIN=$(grep -oP '[a-zA-Z0-9.-]+\.(eastus2\.cloudapp\.azure\.com|com|net|org)' "$CADDYFILE_PATH" | head -1 || echo "$DOMINIO")

# Crear nuevo Caddyfile
cat > /tmp/Caddyfile_new << 'CADDYFILE_EOF'
{
    email admin@example.com
}

DOMAIN_PLACEHOLDER:8443 {
    reverse_proxy n8n:5678 {
        flush_interval -1
    }
}

DOMAIN_PLACEHOLDER {
    reverse_proxy wordpress_app:80 {
        header_up X-Forwarded-Proto {scheme}
        header_up X-Forwarded-For {remote_host}
        header_up X-Real-IP {remote_host}
        header_up Host {host}
    }
}
CADDYFILE_EOF

# Reemplazar el placeholder con el dominio real
sed -i "s/DOMAIN_PLACEHOLDER/$DOMINIO/g" /tmp/Caddyfile_new

echo ""
echo -e "${BLUE}  Nuevo Caddyfile:${NC}"
echo "  ─────────────────────────"
cat /tmp/Caddyfile_new | sed 's/^/  /'
echo "  ─────────────────────────"
echo ""

# Pedir confirmación
echo -e "${YELLOW}  ¿Deseas aplicar esta configuración? (s/n)${NC}"
read -r CONFIRM

if [ "$CONFIRM" != "s" ] && [ "$CONFIRM" != "S" ] && [ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ]; then
    echo -e "${YELLOW}  ℹ Operación cancelada. El Caddyfile no fue modificado.${NC}"
    echo -e "${YELLOW}  El archivo temporal está en /tmp/Caddyfile_new${NC}"
    echo -e "${YELLOW}  Puedes aplicarlo manualmente con:${NC}"
    echo -e "${YELLOW}    sudo cp /tmp/Caddyfile_new ${CADDYFILE_PATH}${NC}"
    exit 0
fi

sudo cp /tmp/Caddyfile_new "$CADDYFILE_PATH"
echo -e "${GREEN}  ✓ Caddyfile actualizado${NC}"

# ===================== PASO 5: Recargar Caddy =====================
echo -e "${YELLOW}[5/6] Recargando Caddy para aplicar SSL...${NC}"

# Recargar la configuración de Caddy sin reiniciar
sudo docker exec "$CADDY_CONTAINER" caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile 2>/dev/null || {
    echo -e "${YELLOW}  ⚠ No se pudo recargar con el path por defecto, intentando alternativas...${NC}"
    # Intentar encontrar el Caddyfile dentro del contenedor
    INTERNAL_PATH=$(sudo docker exec "$CADDY_CONTAINER" find / -name "Caddyfile" -not -path "/proc/*" 2>/dev/null | head -1)
    if [ -n "$INTERNAL_PATH" ]; then
        sudo docker exec "$CADDY_CONTAINER" caddy reload --config "$INTERNAL_PATH" --adapter caddyfile
    else
        echo -e "${YELLOW}  Reiniciando el contenedor de Caddy...${NC}"
        sudo docker restart "$CADDY_CONTAINER"
    fi
}

echo -e "${GREEN}  ✓ Caddy recargado - SSL se está generando automáticamente${NC}"

# ===================== PASO 6: Configurar WordPress para HTTPS =====================
echo -e "${YELLOW}[6/6] Configurando WordPress para HTTPS...${NC}"

# Ejecutar WP-CLI dentro del contenedor para cambiar las URLs
# Primero instalar WP-CLI si no existe
sudo docker exec "$WORDPRESS_CONTAINER" bash -c '
    # Verificar si WP-CLI existe
    if ! command -v wp &> /dev/null; then
        echo "Instalando WP-CLI..."
        curl -sO https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
        chmod +x wp-cli.phar
        mv wp-cli.phar /usr/local/bin/wp
    fi
    
    # Actualizar URLs de WordPress a HTTPS
    wp option update siteurl "https://'"$DOMINIO"'" --allow-root 2>/dev/null || echo "No se pudo actualizar siteurl via WP-CLI"
    wp option update home "https://'"$DOMINIO"'" --allow-root 2>/dev/null || echo "No se pudo actualizar home via WP-CLI"
'

# También agregar configuración de proxy inverso en wp-config.php
sudo docker exec "$WORDPRESS_CONTAINER" bash -c '
    WP_CONFIG="/var/www/html/wp-config.php"
    
    # Verificar si ya tiene la configuración de proxy
    if ! grep -q "HTTP_X_FORWARDED_PROTO" "$WP_CONFIG" 2>/dev/null; then
        # Agregar antes de "That'\''s all, stop editing!"
        sed -i "/\/\* That'\''s all, stop editing\!/i\\
/* Configuración para proxy inverso (Caddy SSL) */\\
if (isset(\\\$_SERVER['\''HTTP_X_FORWARDED_PROTO'\'']) \&\& \\\$_SERVER['\''HTTP_X_FORWARDED_PROTO'\''] === '\''https'\'') {\\
    \\\$_SERVER['\''HTTPS'\''] = '\''on'\'';\\
}\\
define('\''FORCE_SSL_ADMIN'\'', true);\\
" "$WP_CONFIG" 2>/dev/null || {
            # Si falla el sed, intentar agregar al principio después de <?php
            sed -i "/<?php/a\\
/* Configuración para proxy inverso (Caddy SSL) */\\
if (isset(\\\$_SERVER['\''HTTP_X_FORWARDED_PROTO'\'']) \&\& \\\$_SERVER['\''HTTP_X_FORWARDED_PROTO'\''] === '\''https'\'') {\\
    \\\$_SERVER['\''HTTPS'\''] = '\''on'\'';\\
}\\
define('\''FORCE_SSL_ADMIN'\'', true);\\
" "$WP_CONFIG"
        }
        echo "✓ wp-config.php actualizado con configuración SSL"
    else
        echo "✓ wp-config.php ya tiene configuración SSL"
    fi
'

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}   ¡SSL activado exitosamente! 🔒           ${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo -e "${BLUE}URLs con SSL:${NC}"
echo -e "  🌐 Sitio:  ${GREEN}https://${DOMINIO}${NC}"
echo -e "  🔧 Admin:  ${GREEN}https://${DOMINIO}/wp-admin${NC}"
echo -e "  🛒 Tienda: ${GREEN}https://${DOMINIO}/tienda${NC}"
echo -e "  📊 n8n:    ${GREEN}https://${DOMINIO}:8443${NC}"
echo ""
echo -e "${YELLOW}Notas importantes:${NC}"
echo -e "  1. Caddy genera el certificado SSL automáticamente con Let's Encrypt"
echo -e "  2. El certificado puede tardar 1-2 minutos en generarse"
echo -e "  3. n8n sigue accesible en el puerto 8443 con SSL"
echo -e "  4. phpMyAdmin sigue en http://${DOMINIO}:8080 (acceso local)"
echo -e ""
echo -e "${YELLOW}Verificar SSL:${NC}"
echo -e "  curl -I https://${DOMINIO}"
echo ""
echo -e "${YELLOW}Si algo sale mal, restaurar el Caddyfile:${NC}"
echo -e "  sudo cp ${BACKUP_FILE} ${CADDYFILE_PATH}"
echo -e "  sudo docker restart ${CADDY_CONTAINER}"
