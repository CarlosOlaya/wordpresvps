# 🛒 Proyecto CRM E-Commerce - WordPress + WooCommerce

## Estructura del Proyecto

```
woordpress/
├── README.md                          ← Este archivo
├── install_wordpress.sh               ← Script de instalación completo (LAMP + WP + WooCommerce)
├── crear_productos_wpcli.sh           ← Script para crear productos de ejemplo vía WP-CLI
├── configurar_seguridad_ssl.sh        ← Script post-instalación (SSL + Seguridad + Optimización)
├── productos_importacion.csv          ← 20 productos listos para importar en WooCommerce
├── entregables_texto.md               ← Todos los textos/justificaciones de cada fase
└── informe_contexto_ecommerce.md      ← Informe final de 1 página (catálogo, inventario, etc.)
```

## 🚀 Guía Rápida de Implementación

### Prerrequisitos
- VPS Azure iniciada (actualmente detenida)
- Acceso SSH al servidor
- IP: `172.206.0.54`
- DNS: `n8n-carlos-proyecto.eastus2.cloudapp.azure.com`

### Paso 1: Iniciar la VPS
1. Ir a [portal.azure.com](https://portal.azure.com)
2. Buscar la VM → Click **"Iniciar"**
3. Esperar a que el estado cambie a **"En ejecución"**

### Paso 2: Abrir puertos en Azure
En Azure Portal → VM → Redes → Agregar reglas de entrada:
- **Puerto 80** (HTTP) - Prioridad 300
- **Puerto 443** (HTTPS) - Prioridad 310

### Paso 3: Conectarse por SSH
```bash
ssh azureuser@172.206.0.54
```

### Paso 4: Subir y ejecutar el script de instalación
```bash
# Opción A: Subir el archivo desde tu PC
scp install_wordpress.sh azureuser@172.206.0.54:~/

# Opción B: Copiar el contenido directamente en el servidor
nano ~/install_wordpress.sh
# (pegar contenido)

# Dar permisos y ejecutar
chmod +x ~/install_wordpress.sh

# ⚠️ ANTES DE EJECUTAR: Editar contraseñas y email en el script
nano ~/install_wordpress.sh

# Ejecutar
./install_wordpress.sh
```

### Paso 5: Crear productos
```bash
# Subir y ejecutar script de productos
scp crear_productos_wpcli.sh azureuser@172.206.0.54:~/
chmod +x ~/crear_productos_wpcli.sh
./crear_productos_wpcli.sh
```

### Paso 6: Importar productos masivamente
1. Subir `productos_importacion.csv` al wp-admin
2. Ir a **Productos → Todos los productos → Importar**
3. Seleccionar el archivo CSV
4. Mapear columnas y ejecutar

### Paso 7: Seguridad y SSL
```bash
# Subir y ejecutar script de seguridad
scp configurar_seguridad_ssl.sh azureuser@172.206.0.54:~/
chmod +x ~/configurar_seguridad_ssl.sh
# ⚠️ Editar email antes de ejecutar
nano ~/configurar_seguridad_ssl.sh
./configurar_seguridad_ssl.sh
```

## 📊 Resumen de Entregables por Fase

| Fase | Entregable | Archivo | Puntos |
|------|-----------|---------|--------|
| 1 | Entorno + WooCommerce | Capturas + `entregables_texto.md` | 1.0 |
| 3 | Producto simple | Capturas + justificación en `entregables_texto.md` | 0.5 |
| 4 | Inventario + Precios | Capturas + micro-análisis en `entregables_texto.md` | 1.5 |
| 5 | Variables + Digital | Capturas + tabla en `entregables_texto.md` | 0.5 |
| 6 | Importación CSV | `productos_importacion.csv` + capturas | 1.0 |
| 7 | Contexto | `informe_contexto_ecommerce.md` | 0.5 |
| **Total** | | | **5.0** |

## ⚠️ Notas Importantes

1. **CAMBIAR CONTRASEÑAS**: Los scripts tienen contraseñas de ejemplo. **CÁMBIALAS** antes de ejecutar.
2. **EMAIL**: Cambiar `tu_email@ejemplo.com` por tu email real en todos los scripts.
3. **CAPTURAS**: Después de la instalación, tomar las capturas requeridas desde el navegador.
4. **SSL**: Configurar ANTES de poner la tienda en producción.
5. **BACKUPS**: Configurar UpdraftPlus inmediatamente después de la instalación.

## 🔗 URLs Post-Instalación

- **Sitio**: `http://n8n-carlos-proyecto.eastus2.cloudapp.azure.com`
- **Admin**: `http://n8n-carlos-proyecto.eastus2.cloudapp.azure.com/wp-admin`
- **Tienda**: `http://n8n-carlos-proyecto.eastus2.cloudapp.azure.com/tienda`
