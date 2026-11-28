# Slack progress summary, in Spanish

Texts I approved. They show tone, length and structure. Never copy their facts.

## Resumen semanal

````
• Implementación del intercambio de offline expiring tokens para Shopify.
• Fixes de refunds para BigCommerce.
• Soporte para nuevos error statuses en las conversiones de Google (en progreso).
````

## Resumen diario

````
Buen día!
El viernes seguí con mi HD de persistir el estado de las ad accounts de Meta con su historial y terminé los tests del snapshot diario. También saqué una HMA donde el error de Meta al cargar las ad accounts no se mostraba, porque el front lo leía del campo equivocado y siempre caía en el mensaje genérico, y en una HPC agregué un aviso al borrar la integración de Meta para que quede claro que se pierden las condiciones de las audiencias. Además estuve respondiendo bastantes preguntas en el canal de tts.
Hoy sigo con la HD del historial de las ad accounts de Meta para dejarla lista. Status: on track
````

## Estado de varias PRs con una consulta

````
Resumen del momento:
• Apliqué lo que me comentaste para esta PR. Está pendiente el build previo a hacer el merge.
• Hice sync de esta PR con staging y resolví los merge conflicts. Hacen falta 2 reviews.
• Creé esta PR con el fix. Sí podía seguir pasando y lo repliqué en local; adjunté los 2 videos (prueba y fix).
• Quería consultar por la card HMA-8682: se descubrió que el fix ya está en ambientes inferiores (ahora staging) y está como `IN_PROGRESS`. ¿A qué estado la muevo, o la dejo ahí?
````
