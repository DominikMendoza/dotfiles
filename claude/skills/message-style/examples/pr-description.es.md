# Pull request description, in Spanish

Texts I approved. They show tone, length and structure. Never copy their facts.

## Refactor sin cambio de comportamiento

````
Limpia `TrueTrackingService.shouldCreateLeadConversion`. Una vez que pasaba la deduplicación por nombre de tracker, todas las ramas que quedaban devolvían true, así que los chequeos de `EXISTING_LEADS_CONVERSION` y `VALIDATING` nunca cambiaban el resultado. Se quitan los dos.

Sin cambio de comportamiento. Una lead conversion se sigue omitiendo solo cuando el lead ya tiene una con el mismo nombre de tracker y el mismo tipo de adspend (mismo business y pixel en Facebook, mismo ad management id en Google). `EXISTING_LEADS_CONVERSION` se sigue aplicando donde corresponde, en `LeadOptInService`, antes de armar la conversion.

También actualiza el mensaje del assert de `existingLeadsConversionMetadataDoesNotRescueAnExactTrackerMatch`, que describía el orden de los chequeos eliminados.
````

## Bugfix explicado por comportamiento

````
Hace que los refunds de productos específicos en BigCommerce caigan en las ventas de esos productos. Antes, cada refund parcial se repartía entre todas las ventas de la orden según el precio, así que reembolsar un producto también reducía los otros. Ahora, cuando se reembolsa un producto, leemos qué líneas de la orden marca BigCommerce como reembolsadas y aplicamos el valor reembolsado de cada línea a su propia venta. Los refunds por monto personalizado se siguen repartiendo entre las ventas de la orden, y los refunds totales se comportan como antes.

**Cada evento de refund recalcula el monto reembolsado de cada venta a partir de lo que BigCommerce reporta para toda la orden**, así que un evento repetido no cambia nada, y los refunds por ítem y por monto personalizado de una misma orden suman el total de BigCommerce sin importar el orden. Las demás integraciones no se ven afectadas: el paso del refund se movió a un nuevo hook `applyRefundToSales` que mantiene el comportamiento anterior por defecto.
````

## Bugfix parcial con follow-up

````
Hace que los webhooks de refund de BigCommerce registren el monto realmente reembolsado. Antes, cada evento de refund reembolsaba el precio completo de la venta, así que un refund parcial en BigCommerce mostraba toda la venta como reembolsada. Ahora el evento de refund trae la orden con `BigCommerceApiClient.getOrderInformation`, lee `refunded_amount` y lo pasa por `BigCommerceEventDTO.refundedAmount`. Cuando `refunded_amount` cubre `total_inc_tax`, cada venta se reembolsa completa, así que los refunds totales no cambian.

**Reviewers:** un webhook de refund ahora hace una llamada extra a BigCommerce. Cuando esa llamada falla o no devuelve nada, `completeRefundInformation` lanza `InvalidAPIResponseException` en lugar de escribir un refund total, y el siguiente evento de refund de la orden lo recupera porque `refunded_amount` es acumulado. Un evento de refund cuya orden no reporta monto reembolsado se descarta, y el refund total lo sigue aplicando el evento `Refunded` de order-updated.

**Limitación conocida:** `refunded_amount` es a nivel de orden, así que en órdenes con varias ventas se reparte en proporción al precio, no según los ítems realmente reembolsados. Los refunds por ítem quedan para una **card de follow-up**. Las ventas reembolsadas antes de este cambio no se corrigen. Eso necesita un data fix aparte.
````

## Feature detrás de un flag

````
Agrega los access tokens app-only de Shopify detrás del flag `SHOPIFY_APP_ONLY_TOKENS`, antes de que Shopify pase las apps públicas a offline tokens que expiran. En los productos con el flag y una integración por app pública, cada llamada a la Admin API ahora obtiene su token de `ShopifyAccessTokenProvider`. Este pide el token con el grant de client credentials y un client assertion firmado con RS256 (`shopify.app-only.key-id`, `shopify.app-only.private-key`), y lo guarda en Redis por tienda hasta dos minutos antes de que expire. Las custom apps y los productos sin el flag siguen usando el token guardado. Con el flag encendido, la instalación por OAuth también pide un offline token que expira (`expiring=1`).

Cuando Shopify rechaza un token, `invalidateIntegrationTokenExpired` primero intenta obtener un token app-only nuevo, y la integración sigue activa si Shopify lo emite. **Un 400, 401 o 403 en el pedido del token significa que la app fue desinstalada: lanza** `GenericInvalidTokenException`, así que la integración se desactiva y la notificación de token expirado sale como antes. Un 5xx o una falla al firmar lanza una runtime exception y no desactiva nada.

Además: Air descarta su info de tienda cacheada por 24h cuando falla un fetch nativo de Shopify, para no reusar un token expirado. `ShopifyAPIClient` ignora las cookies con un nuevo hook `GenericClient.getCookieSpec`. Los secrets nuevos están en `Secrets-General.sh` y `task-def.json`, y las credenciales de QA en `app.properties`. El refresh token del offline token que expira no se guarda, así que **apagar el flag en una tienda conectada mientras estaba encendido la deja con un token expirado.**
````

## Follow-up corto de UI

````
Follow-up de [#23205](link). Cuando Meta rechaza el pedido de ad accounts, el backend ahora responde con un 400 y el motivo en `errors.error`, pero la UI leía `error` en el nivel superior. La UI siempre mostraba el texto genérico "Meta did not return the ad accounts of this integration.", así que con un token expirado le decía al usuario que probara más tarde en lugar de refrescar el token.

Los tres lugares que cargan las ad accounts de Meta ahora leen `errors.error`, igual que el resto de la UI lee estos errores: la tabla de Ad Accounts y las pestañas Events y Lead Ads en `FacebookIntegrationOverviewComponent`, el toast en `FacebookIntegrationComponent`, y la recarga después de las acciones sobre cuentas en `FacebookIntegrationGeneralComponent`. **El texto genérico ahora se muestra solo cuando el pedido no recibe respuesta**, por ejemplo en un timeout.
````
