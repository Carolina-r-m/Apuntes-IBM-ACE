# Cómo probar este ejercicio

> **Sin probar.** Estos proyectos los he generado a mano a partir de la estructura de proyectos reales de ACE, pero no se han abierto en un Toolkit ni desplegado. Si el Toolkit marca algún error al importar, repasa las propiedades de los nodos (están indicadas abajo).

## 1. Importar en el Toolkit
1. `File > Import > General > Existing Projects into Workspace`.
2. Elige **Select archive file** y el zip `Ej01_Biblioteca.zip`.
3. Marca el proyecto `Ej01_Biblioteca` y pulsa **Finish**.
4. Crea (o usa) un servidor de integración y arrastra la aplicación `Ej01_Biblioteca` para desplegarla (o genera el `.bar`).

## 2. Crear las colas (MQ Explorer)
Opción A: en MQ Explorer, botón derecho en **Queues > New > Local Queue** para `BIBLIOTECA.ENTRADA` y `BIBLIOTECA.SALIDA`.
Opción B: con el script [crear_colas.mqsc](mq/crear_colas.mqsc), desde una consola de MQ:
```
runmqsc NOMBRE_DEL_GESTOR < crear_colas.mqsc
```
El gestor de colas es el que tenga tu nodo de integración. Si usas otro, indícalo en la propiedad *Queue manager name* de los nodos MQ.

## 3. Probar
1. En MQ Explorer: botón derecho en `BIBLIOTECA.ENTRADA` > **Put Test Message**.
2. En *Message data* pulsa **From file** y elige un fichero de la carpeta [mq](mq/).
3. Mira el resultado en `BIBLIOTECA.SALIDA` (botón derecho > **Browse Messages**).

| Fichero | Resultado esperado |
|---|---|
| `mensaje_ok.json` | Salida con 2 libros (los de más de 100 páginas) y `total` 2 |
| `mensaje_sin_titulo.json` | Error: falta el título en el libro 2 |

Si un mensaje da error, no llega a `BIBLIOTECA.SALIDA`. Mira dónde ha quedado en la cola de backout o en la `SYSTEM.DEAD.LETTER.QUEUE`, y en el log del servidor de integración.

## Propiedades de los nodos
- **MQ Input**: cola `BIBLIOTECA.ENTRADA`, *Message domain* `JSON`.
- **MQ Output**: cola `BIBLIOTECA.SALIDA`.
