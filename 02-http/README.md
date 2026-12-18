# 02 · Nodos HTTP

## La idea
Un flujo que **recibe una petición HTTP**, la procesa y **devuelve una respuesta**. Opcionalmente, el flujo puede **llamar a otro servicio** por HTTP.

## Nodos
- **HTTPInput**: recibe la petición. Se configura la *URL* del servicio.
  [Documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-httpinput-node)
- **HTTPReply**: devuelve la respuesta a quien llamó.
  [Documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-httpreply-node)
- **HTTPRequest**: el flujo hace una llamada a un servicio externo.
  [Documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-httprequest-node)

## Flujo mínimo
```
HTTPInput (/biblioteca/libros) --> Compute --> HTTPReply
```

## Para probar
Con el navegador o una herramienta de peticiones (por ejemplo `curl`) se llama a la URL del servicio y se mira la respuesta.

## Apuntes
- HTTPInput y HTTPReply van siempre **en pareja** en el mismo flujo.
- Con JSON, el cuerpo queda en `InputRoot.JSON.Data`.
