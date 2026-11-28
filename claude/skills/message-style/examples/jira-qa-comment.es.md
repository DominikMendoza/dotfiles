# Jira QA comment, in Spanish

Texts I approved. They show tone, length and structure. Never copy their facts.

## Bugfix con pasos y valores concretos

````
El monto del refund ahora viene de BigCommerce, así que un refund parcial reduce solo la parte reembolsada de la venta. Los refunds totales y las ventas reembolsadas antes de este release deberían comportarse como antes.

1. Crear una orden de 29.95 con la integración de BigCommerce conectada y hacer un **refund parcial de 15.00**. La columna Refund del CRM muestra **15.00**, no 29.95, y la venta no queda marcada como reembolsada por completo.
2. Hacer un segundo refund parcial de 5.00 sobre la misma orden. El CRM muestra el acumulado de **20.00**, sin contar doble.
3. Hacer un refund total sobre una orden nueva. La venta muestra su precio completo como reembolsado, como antes.
4. Reembolsar una orden con un cambio de estado a `Refunded` y después con un evento de refund. La venta aparece reembolsada una sola vez, **sin monto duplicado**.
5. Abrir una venta reembolsada antes de este release. Conserva su monto reembolsado anterior, porque este cambio no lo corrige.
````

## Feature detrás de un flag, con una rotura conocida

````
Las tiendas de Shopify conectadas por la app pública ahora usan tokens de corta duración que se renuevan solos. Esto está detrás del feature flag `SHOPIFY_APP_ONLY_TOKENS`, que hay que **activar en el producto de prueba antes de conectar la tienda**.

1. Con el flag encendido, conectar una tienda de Shopify desde cero por la app pública. La conexión funciona, se crea el web pixel y la integración queda `ACTIVE`.
2. Dejar esa tienda conectada **más de 1 hora**, y después crear órdenes y actualizar clientes en Shopify. Las ventas y los leads siguen llegando a Hyros, la integración sigue `ACTIVE` y **no aparece ninguna notificación de token expirado**.
3. Desinstalar la app desde el admin de Shopify y volver a conectar la misma tienda desde Hyros. La desinstalación deja la integración `INACTIVE` con la notificación de app desinstalada, y la reconexión **funciona al primer intento**, sin error de auth.
4. Regresión con el flag apagado: conectar una tienda por la app pública y otra por una custom app. Las dos se comportan como antes, y los tokens no expiran.

**Rotura esperada al apagar el flag:** una tienda conectada con el flag encendido deja de funcionar si el flag se apaga después. En más o menos 1 hora su token expira, la integración pasa a `INACTIVE` y el usuario recibe la notificación de token expirado. Es un caso conocido y contemplado. Se arregla reconectando la tienda con el flag apagado.
````

## Refactor sin cambio de comportamiento

````
Es una limpieza sin cambio de comportamiento esperado. El objetivo es una pasada de regresión sobre las lead conversions.

1. Un lead nuevo hace opt-in desde un click en un anuncio. Se crea una lead conversion.
2. El mismo lead vuelve a hacer opt-in. Con `EXISTING_LEADS_CONVERSION` apagado, no se crea nada nuevo. Con el flag encendido, tampoco hay duplicado para el mismo evento.
3. El mismo lead coincide con una regla que tiene otro nombre de evento. Se crea una segunda conversion para ese evento.
4. Producto con dos integraciones de Facebook en pixels distintos. Cada pixel recibe su propia conversion, sin duplicados por pixel.
5. Las reglas diferidas (la conversion empieza en `VALIDATING`) y las lead conversions de Google Ads se crean una sola vez, sin duplicados ante eventos repetidos.
````

## Lista de comportamientos esperados

````
1. Un agente sigue corriendo cuando su inbox solo de SDR necesita reconexión.
2. Si esa integración también envía emails de marketing, el agente igual se detiene.
3. El usuario recibe una notificación nueva de "SDR paused" que lista los agentes afectados.
4. Las respuestas y los forwards de SDR en el inbox roto fallan, y el lead sigue avanzando.
5. Los chequeos de respuestas saltan la integración rota, y los hilos en espera expiran a `EXCEEDED`.
6. Cuando expira el flag de 2 horas, Air le pregunta a Hyros el estado real de la integración.
7. Si la integración solo necesita reconexión, Air conserva sus hilos y no envía una notificación falsa de "integration deleted".
8. Si la integración fue eliminada, Air detiene sus hilos, como antes.
9. Un error de red con Hyros ya no detiene los hilos. Air reintenta en el siguiente chequeo.
10. Después de reconectar, los chequeos de respuestas vuelven a funcionar sin reiniciar el agente.
````
