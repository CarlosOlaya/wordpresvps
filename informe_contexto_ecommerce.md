# Informe de Contexto E-Commerce: Catálogo, Inventario, Envíos, Pagos, Seguridad y Métricas

**Proyecto:** CRM E-Commerce con WordPress + WooCommerce  
**Plataforma:** Azure VPS (Standard B2s) - Ubuntu Linux  
**Fecha:** Marzo 2026  
**Autor:** Carlos - Proyecto CRM

---

## 1. Catálogo de Productos

El catálogo es la vitrina digital del negocio. Se estructuró con **categorías jerárquicas** (Alimentos > Café, Accesorios > Filtros, Equipos > Molinos, Digital > E-books) para facilitar la navegación y el filtrado. Se implementaron tres tipos de productos:

- **Productos simples**: Para artículos con una sola presentación (café de un solo origen, accesorios).
- **Productos variables**: Para artículos con opciones (talla/color en ropa, molienda/tostión en café), permitiendo gestionar inventario por variación.
- **Productos digitales**: Para descargas sin logística física (e-books, cursos online), configurados como virtuales y descargables.

Cada producto incluye descripción larga (SEO + información detallada), descripción corta (pitch de venta en 2-4 líneas), SKU único para trazabilidad, e imágenes múltiples para mejorar la conversión.

---

## 2. Inventario

La gestión de inventario se activó a nivel de producto con **stock tracking** habilitado. Parámetros configurados:

| Parámetro | Configuración | Justificación |
|-----------|--------------|---------------|
| **SKU** | Código único por producto (CAF-001, TER-001...) | Trazabilidad y control logístico |
| **Track Stock** | Activado | Descuento automático al comprar |
| **Umbral bajo stock** | 10 unidades | Alerta temprana para reabastecimiento |
| **Backorders** | No permitidos | Evitar vender lo que no hay |

**¿Qué pasa si habilito compras con inventario en 0?** Permitir pedidos sin stock (backorders) puede servir para productos con reposición garantizada y rápida, como preventa de un lote conocido. Sin embargo, el **riesgo es alto**: se compromete al cliente a una entrega sin fecha cierta, se generan expectativas incumplidas si el proveedor falla, aumenta la tasa de cancelaciones y devoluciones, se deteriora la reputación de la tienda en reseñas, y se complica la contabilidad al registrar ingresos por productos no entregados. Solo es recomendable bajo un modelo de "hecho a pedido" o con acuerdos sólidos de proveedor.

---

## 3. Envíos

Se configuraron **zonas de envío** para cubrir la operación logística:

| Zona | Cobertura | Método | Costo |
|------|-----------|--------|-------|
| Local | Bogotá | Envío local / Domicilio | $ 8,000 COP |
| Nacional | Colombia (otras ciudades) | Envío estándar (transportadora) | $ 15,000 COP |
| Nacional Express | Colombia | Envío express (1-2 días) | $ 25,000 COP |

- Los **productos digitales** están marcados como virtuales: no requieren envío.
- Se configuraron **peso y dimensiones** en productos físicos para calcular costos de envío en caso de integración con transportadoras programáticas.
- Se planifica la integración futura con APIs de empresas como Servientrega, Coordinadora o Envía para cotización automática.

---

## 4. Pagos

Se configuraron los siguientes métodos de pago:

| Método | Estado | Uso |
|--------|--------|-----|
| **Transferencia bancaria** | Activo (Pruebas) | Método manual: el cliente transfiere y se verifica |
| **Contra entrega** | Activo (Pruebas) | Pago al recibir el producto |
| **PayU / ePayco** | Planificado | Pasarelas de pago colombianas para tarjetas |

> **Nota**: Para producción, se debe integrar una pasarela de pago certificada PCI-DSS como PayU Latam, ePayco o MercadoPago, que son las más utilizadas en Colombia. WooCommerce soporta estas mediante plugins específicos.

---

## 5. Roles y Seguridad

### Roles configurados

| Rol | Responsabilidades | ¿Quién lo usa? |
|-----|-------------------|-----------------|
| **Administrador** | Acceso total: plugins, temas, usuarios, configuración | Dueño/desarrollador del proyecto |
| **Shop Manager** | Gestión de productos, pedidos, cupones, clientes | Encargado de la tienda |
| **Editor** | Creación y edición de contenido (blog, páginas) | Equipo de marketing/contenido |

**¿Por qué separar roles?** El principio de **menor privilegio** dicta que cada usuario solo debe tener acceso a lo que necesita. Un shop manager no debería poder instalar plugins (riesgo de seguridad), y un editor no necesita ver datos financieros de pedidos. Esto reduce la superficie de ataque y minimiza errores humanos.

### Checklist de Seguridad

- [x] **Usuario administrador seguro**: No se usa "admin", se usa nombre personalizado
- [x] **Contraseñas fuertes**: Mínimo 16 caracteres, combinación de mayúsculas, minúsculas, números y símbolos
- [x] **Plugin de seguridad**: Wordfence instalado (firewall + escaneo de malware)
- [x] **Backups**: UpdraftPlus instalado (respaldos programados)
- [x] **Actualizaciones**: Sistema operativo y WordPress actualizados
- [x] **Plugins mínimos**: Solo los estrictamente necesarios instalados (reduce vectores de ataque)
- [x] **Permisos de archivos**: 755 para directorios, 644 para archivos
- [ ] **SSL/HTTPS**: Pendiente configurar Let's Encrypt (CRÍTICO para producción)
- [ ] **2FA**: Pendiente activar autenticación de dos factores para admin
- [ ] **Límite de intentos de login**: Configurar en Wordfence

### Impuestos

En Colombia, el IVA general es del **19%**. Para productos alimenticios (café), aplica la canasta familiar que puede tener IVA del **0% o 5%** según la categoría. Se habilitó el módulo de impuestos en WooCommerce con la siguiente configuración:

- Clase estándar: 19% (accesorios, equipos, ropa)
- Clase reducida: 5% (alimentos procesados)
- Tasa cero: 0% (productos digitales educativos, si aplica exención)

> La configuración fiscal debe validarse con un contador para cumplir la normativa DIAN vigente.

---

## 6. Métricas Clave para Medir

| Métrica | Qué mide | Meta sugerida |
|---------|----------|---------------|
| **Tasa de conversión** | % visitantes que compran | 2-3% (e-commerce promedio) |
| **Tasa de abandono de carrito** | % carritos creados sin checkout | < 70% |
| **Ticket promedio** | Valor promedio por pedido | Incrementar 10% trimestral |
| **Stockout rate** | % productos sin stock | < 5% |
| **Customer Lifetime Value (CLV)** | Valor total del cliente en el tiempo | Monitorear y optimizar |
| **Costo de adquisición (CAC)** | Cuánto cuesta conseguir un cliente | CAC < CLV siempre |
| **Net Promoter Score (NPS)** | Satisfacción y recomendación | > 50 |

### Herramientas de medición recomendadas:
- **Google Analytics 4** + WooCommerce Integration
- **WooCommerce Analytics** (reporte nativo)
- **Google Search Console** (visibilidad orgánica)
- **Hotjar** (mapas de calor, grabaciones de sesión)

---

## Conclusión

El proyecto CRM E-Commerce va más allá de "montar una tienda online". Es la intersección de **tecnología** (infraestructura estable en Azure), **operaciones** (inventario, envíos, pagos), **seguridad** (protección de datos de clientes) y **negocio** (métricas para toma de decisiones). Un e-commerce mal configurado no solo pierde ventas: pierde confianza, y la confianza en el comercio digital es el activo más difícil de recuperar.
