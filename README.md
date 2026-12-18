# Apuntes IBM ACE

Apuntes personales de **IBM App Connect Enterprise (ACE / IIB)** tomados durante mis prácticas en **IBM**. Están escritos en español y pensados como chuleta para consultar y para repasar.

> **Importante:** este repositorio **no contiene ejercicios ni material de la formación**. Todos los ejemplos son **inventados** (un caso genérico de «biblioteca») y los enlaces apuntan a la documentación pública de IBM.

## Herramientas

- **IBM Integration Toolkit**: entorno de desarrollo donde se crean aplicaciones y flujos de mensajes.
- **IBM MQ** (colas): para probar los flujos con mensajes.
- Documentación oficial usada como referencia: [IBM Integration Bus 10.0.0](https://www.ibm.com/docs/es/integration-bus/10.0.0)

## Índice

| Carpeta | Contenido |
|---|---|
| [01-mq](01-mq/README.md) | Nodos MQInput y MQOutput |
| [02-http](02-http/README.md) | Nodos HTTPInput, HTTPReply y HTTPRequest |
| [03-file](03-file/README.md) | Nodos FileInput y FileOutput |
| [04-esql-basico](04-esql-basico/README.md) | Nodo Compute y ESQL básico |
| [05-recorrer-estructuras](05-recorrer-estructuras/README.md) | Recorrer listas con `REFERENCE` + `WHILE` |
| [06-trazas-logs](06-trazas-logs/README.md) | Cómo plantear las trazas (logs) |
| [07-publicador-suscriptores](07-publicador-suscriptores/README.md) | Organizar publicador y suscriptores en aplicaciones |
| [08-manejo-errores](08-manejo-errores/README.md) | Detectar y lanzar errores, manejadores |
| [ejercicios-propuestos](ejercicios-propuestos/README.md) | Ejercicios inventados para practicar (enunciado y solución) |

## Cómo escribo el ESQL

Soy principiante, así que sigo siempre el mismo estilo:

1. Código **sencillo y paso a paso**, varias líneas claras antes que una «inteligente».
2. Comentarios numerados (`-- 1. ...`, `-- 2. ...`) que explican cada paso.
3. Recorro estructuras con `REFERENCE` + `WHILE` + `LASTMOVE` + `MOVE ... NEXTSIBLING`.
4. Si no puedo explicarlo línea a línea, no lo uso.
