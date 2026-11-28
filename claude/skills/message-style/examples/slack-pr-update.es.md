# Slack message about a PR, in Spanish

Texts I approved. They show tone, length and structure. Never copy their facts.

## Bugfix corto

````
Dejo otra PR, para el HMA que habla de caracteres ilegales en las URLs. En lugar de descartarlos directamente, revisé los logs y noté que suelen usarse en CDNs para obtener imágenes de distinta resolución de forma dinámica. Lo que hice ahora es remover eso para obtener la imagen de forma regular.
````

## Bugfix con la causa explicada

````
Buenas, dejo PR para este HAT. Noté que para detectar emails de la suite de Google estábamos usando el dominio, lo cual no es muy acertado, ya que hay muchas cuentas de la suite de Google con dominio custom. Así que agregué una verificación en base al host.
````

## Feature detrás de un flag

````
Buenas, dejo PR agregando llamadas directas a Shopify en caso de que la web sea de Shopify y el usuario tenga una integración disponible. Se activa con la FF `AIR_SHOPIFY_NATIVE_SCRAPING`. Ya está con coverage :pepe-ok:
````

## PR grande con lista de cambios

````
Buenas, dejo PR para permitir que se puedan captar respuestas enviadas desde cualquier otra integración y que tengan como reply-to al sender de la integración SMTP.
• Se cambió la estrategia para enviar el identificador mediante los correos electrónicos.
• Afiné el filtro de IMAP para encontrar mejor las respuestas.
• Se agregó una sección adicional a los templates para los "identificadores de seguimiento".
    ◦ No hace falta volver a generar los templates.
    ◦ Si no son emails de SDR, no se envían estos identificadores.
• Se ajustó la clase `SMTPEmailClient` para que pueda ser testeada de forma más sencilla, y se crearon sus test cases.
````

## Una card dividida en dos PRs

````
Buenas chicos, respecto a la card AIR-1816 voy a dejar 2 PRs, dada la naturaleza de ambos cambios. Así es más sencillo de digerir:
• PR para que el prospect analysis soporte otros providers además de Anthropic, de momento OpenAI.
• PR en draft para agregar un nuevo campo que diferencia los modelos que soportan structured outputs, que usamos en otros contextos también. Está en draft porque, luego de hacer merge de la anterior, planeo mergearla a develop también. Lo habilité como checkbox deshabilitado por default desde la UI de models. Ahí dejo videíto :pepe-ok:
````

## Decisión tomada y paso manual después del merge

````
Buenas, paso PR para agregar el nuevo tipo de ecom. Luego de acuerdos se decidió que sea un modelo basado en ecom promotional, pero con las instrucciones de descuento ya incluidas. A su vez, se tiene que crear una estrategia en QA y PROD para que esté todo bien; luego de mergearla la creo a mano. Es idéntica a la promotional, pero varían unas instrucciones en el html generator.
````

## PR con puntos abiertos por definir

````
Dejo PR con el job de migración para los TPT.
Hay cosas que podemos definir y charlar:
• El job está configurado para correr cada 10 días.
• Le coloqué una property para probar, con valor por defecto de 10k.
• La migración la metí en la 167/01. Aún no está claro cómo vamos a incorporar ello, así que el número no es definitivo.
````
