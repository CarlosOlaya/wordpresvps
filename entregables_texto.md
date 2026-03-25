# Entregables de Texto - Proyecto CRM E-Commerce

## Fase 1: ¿Por qué el e-commerce necesita base técnica estable?

Un e-commerce necesita una base técnica estable porque es el equivalente digital de los cimientos de un edificio comercial. Si el servidor cae, las ventas se detienen inmediatamente y cada minuto de inactividad es dinero perdido. Si la base de datos se corrompe, se pierden pedidos, historial de clientes y datos financieros críticos. Si los enlaces permanentes no están bien configurados, los motores de búsqueda no indexan los productos correctamente, lo que mata la visibilidad orgánica y el tráfico gratuito. Además, un entorno mal configurado es un blanco fácil para ataques de fuerza bruta, inyección SQL y malware, que pueden comprometer datos de pago de los clientes y generar responsabilidad legal bajo la ley de protección de datos (Ley 1581 en Colombia). La estabilidad técnica no es un lujo ni un capricho de ingeniero: es el requisito mínimo para que una operación comercial funcione 24/7 sin interrupciones.

---

## Fase 2: Mini-mapa del flujo E-Commerce

```
📦 Catálogo      →  El cliente navega, busca y descubre productos
    ↓
🛒 Carrito       →  Agrega productos, ajusta cantidades, ve subtotal  
    ↓
💳 Checkout      →  Ingresa datos de envío, selecciona pago, confirma
    ↓
📋 Orden         →  Se genera pedido con número único, se descuenta stock
    ↓
💰 Pago          →  Se procesa el pago (pasarela o manual)
    ↓
📬 Envío         →  Se prepara, empaca y despacha el producto
    ↓
✅ Entregado     →  Cliente recibe, se actualiza estado, opción de reseña
```

**Punto de contexto:** WooCommerce es la "operación" completa. Si falla el inventario, vendes productos que no tienes y quedas mal con el cliente. Si falla el checkout, el cliente abandona con frustración (y jamás vuelve). Si fallan los envíos, el cliente paga pero nunca recibe. Cada eslabón de la cadena depende del anterior y cualquier ruptura genera pérdida económica y reputacional.

---

## Fase 3: ¿Qué diferencia la descripción corta de la larga en ventas?

La **descripción corta** es el *elevator pitch* del producto: aparece junto al precio y botón de comprar, y su función es **convencer rápido**. Son 2-4 líneas que deben responder "¿por qué debería comprar esto?" con beneficios claros y lenguaje directo. Es lo primero (y a veces lo único) que lee el cliente.

La **descripción larga** es la *ficha técnica completa*: aparece más abajo en la página y su función es **informar en detalle**. Incluye especificaciones, materiales, instrucciones de uso, dimensiones, y toda la información que el cliente necesita para justificar racionalmente una compra que ya decidió emocionalmente con la descripción corta.

En términos de conversión: la **descripción corta genera el deseo** (venta emocional), la **descripción larga elimina las dudas** (venta racional). Un producto con solo descripción larga aburre; uno con solo descripción corta genera desconfianza. Se necesitan ambas para maximizar conversiones.

---

## Fase 4: ¿Qué pasa si habilito compras con inventario en 0?

Permitir compras con inventario en cero (backorders) es una espada de doble filo:

**Beneficios potenciales:** No se pierden ventas por productos temporalmente agotados, funciona bien para modelos de "hecho a pedido" o drop-shipping, y permite capturar la intención de compra cuando hay demanda alta con producción limitada.

**Riesgos reales (y son muchos):** Se compromete una entrega sin fecha cierta, generando ansiedad en el cliente. Si el proveedor falla o retrasa, la tienda queda como irresponsable. Las cancelaciones y devoluciones aumentan significativamente. Los costos de servicio al cliente se disparan por consultas de "¿dónde está mi pedido?". Se registran ingresos por productos no entregados, lo que complica la contabilidad. Y lo más grave: se pierde la confianza del cliente, que en e-commerce es el activo más valioso y difícil de recuperar. **Recomendación: no habilitarlo salvo en modelos de negocio que lo justifiquen explícitamente.**

---

## Fase 5: Tabla de Tipos de Producto

| Producto | Tipo | ¿Por qué ese tipo? |
|----------|------|---------------------|
| Camiseta Barista Profesional | **Variable** | Tiene variaciones de talla (S/M/L/XL) y color (Negro/Blanco/Café). Cada combinación tiene stock independiente y potencialmente precio diferente. Un producto simple no puede manejar estas combinaciones. |
| Paquete de Café Molido Selección | **Variable** | Varía por nivel de tostión (Claro/Medio/Oscuro) y tipo de molienda (Espresso/Filtro/Prensa). El customer elige su combinación preferida y cada variación puede tener stock y precio diferente. |
| Guía del Café - E-book PDF | **Digital (Simple Virtual)** | Es un archivo descargable sin logística física. Se marca como "virtual" (sin envío) y "descargable" (se entrega link de descarga tras pago). No necesita inventario porque es un archivo digital ilimitado. |

---

## Fase 6: ¿Qué riesgos de calidad de datos existen en importación masiva?

1. **Duplicación de SKUs**: Si el CSV contiene SKUs que ya existen en la base de datos, puede duplicar productos o sobrescribir información valiosa sin aviso, generando inconsistencias en el catálogo.

2. **Codificación de caracteres**: Archivos CSV creados en Excel a veces pierden las tildes, eñes y caracteres especiales si no se guardan en UTF-8, resultando en descripciones ilegibles ("Café" → "CafÃ©") que dañan la imagen profesional.

3. **Formateo de precios**: Los separadores de miles y decimales varían entre países (45.000 vs 45,000 vs 45000). Un precio mal formateado puede convertir un producto de $45,000 COP en $45 COP o en $45,000,000.

4. **URLs de imágenes rotas**: Si las URLs de imágenes en el CSV apuntan a enlaces temporales, servidores caídos o rutas incorrectas, los productos quedan sin imagen, reduciendo drásticamente la tasa de conversión.

5. **Categorías inexistentes**: Si el CSV referencia categorías que no existen en WooCommerce, puede crearlas automáticamente con nombres mal escritos o estructura incorrecta, contaminando la taxonomía del catálogo. Es fundamental mapear y validar las categorías antes de importar.
