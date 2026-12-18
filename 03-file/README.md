# 03 · Nodos File

## La idea
Un flujo que **lee un fichero** de una carpeta o **escribe uno** en ella.

## Nodos
- **FileInput**: lee ficheros de un directorio de entrada.
  [Documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-fileinput-node)
- **FileOutput**: escribe el mensaje en un fichero.
  [Documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-fileoutput-node)
- **FileRead**: lee un fichero dentro del flujo.
  [Documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-fileread-node)

## Flujo mínimo
```
FileInput --> Compute --> FileOutput
```

## Patrón MQ – HTTP – File (genérico)
Un mismo mensaje puede entrar por una cola, llamar a un servicio y guardarse en fichero:
```
MQInput --> Compute --> HTTPRequest --> Compute --> FileOutput
```

## Apuntes
- Las rutas de directorio dependen del equipo: ponlas siempre como propiedad configurable, no fijas en el código.
