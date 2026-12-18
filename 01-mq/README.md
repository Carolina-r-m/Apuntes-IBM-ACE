# 01 · Nodos MQ

## La idea
Un flujo que **lee un mensaje de una cola** y **escribe otro en otra cola**. MQ es el «buzón» por donde entran y salen mensajes.

## Nodos
- **MQInput**: recibe el mensaje de una cola de entrada. En la propiedad *Queue name* se indica la cola.
  [Documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-mqinput-node)
- **MQOutput**: escribe el mensaje en una cola de salida.
  [Documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-mqoutput-node)
- **MQGet**: lee un mensaje de una cola dentro del flujo (no al inicio).
  [Documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-mqget-node)

## Flujo mínimo
```
MQInput (COLA.ENTRADA) --> Compute --> MQOutput (COLA.SALIDA)
```

## Para probar
1. Despliega la aplicación en el integration server.
2. Pon un mensaje de prueba en la cola de entrada.
3. Comprueba que aparece el resultado en la cola de salida.

## Apuntes
- Los nombres de cola de estos ejemplos son inventados; usa los de tu entorno.
- Si el flujo falla, el mensaje puede ir a la cola de fallos o quedar en la cola de entrada, según la configuración.
