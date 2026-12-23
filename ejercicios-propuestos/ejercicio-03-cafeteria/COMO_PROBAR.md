# Cómo probar este ejercicio

> **Sin probar.** Estos proyectos los he generado a mano a partir de la estructura de proyectos reales de ACE, pero no se han abierto en un Toolkit ni desplegado. Si el Toolkit marca algún error al importar, repasa las propiedades de los nodos (están indicadas abajo).

## 1. Importar en el Toolkit
1. `File > Import > General > Existing Projects into Workspace`.
2. Elige **Select archive file** y el zip `Ej03_Cafeteria.zip`.
3. Marca el proyecto `Ej03_Cafeteria` y pulsa **Finish**.
4. Crea (o usa) un servidor de integración y arrastra la aplicación `Ej03_Cafeteria` para desplegarla (o genera el `.bar`).

## 2. Crear las colas (MQ Explorer)
Opción A: en MQ Explorer, botón derecho en **Queues > New > Local Queue** para `CAFETERIA.PEDIDOS` y `CAFETERIA.RESUMEN`.
Opción B: con el script [crear_colas.mqsc](mq/crear_colas.mqsc), desde una consola de MQ:
```
runmqsc NOMBRE_DEL_GESTOR < crear_colas.mqsc
```
El gestor de colas es el que tenga tu nodo de integración. Si usas otro, indícalo en la propiedad *Queue manager name* de los nodos MQ.

## 3. Probar
1. En MQ Explorer: botón derecho en `CAFETERIA.PEDIDOS` > **Put Test Message**.
2. En *Message data* pulsa **From file** y elige un fichero de la carpeta [mq](mq/).
3. Mira el resultado en `CAFETERIA.RESUMEN` (botón derecho > **Browse Messages**).

| Fichero | Resultado esperado |
|---|---|
| `pedido_grande.json` | Total 24.40, descuento 2.44, `totalFinal` 21.96 |
| `pedido_pequeno.json` | Total 3.00, descuento 0, `totalFinal` 3.00 |
| `pedido_cantidad_cero.json` | Error: cantidad no válida en la línea 2 |
| `pedido_sin_mesa.json` | Error: falta el número de mesa |

Si un mensaje da error, no llega a `CAFETERIA.RESUMEN`. Mira dónde ha quedado en la cola de backout o en la `SYSTEM.DEAD.LETTER.QUEUE`, y en el log del servidor de integración.

## Propiedades de los nodos
- **MQ Input**: cola `CAFETERIA.PEDIDOS`, *Message domain* `JSON`.
- **MQ Output**: cola `CAFETERIA.RESUMEN`.
