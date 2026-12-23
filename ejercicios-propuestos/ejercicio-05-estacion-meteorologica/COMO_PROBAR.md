# Cómo probar este ejercicio

> **Sin probar.** Estos proyectos los he generado a mano a partir de la estructura de proyectos reales de ACE, pero no se han abierto en un Toolkit ni desplegado. Si el Toolkit marca algún error al importar, repasa las propiedades de los nodos (están indicadas abajo).

## 1. Importar en el Toolkit
1. `File > Import > General > Existing Projects into Workspace`.
2. Elige **Select archive file** y el zip `Ej05_Meteo.zip`.
3. Marca el proyecto `Ej05_Meteo` y pulsa **Finish**.
4. Crea (o usa) un servidor de integración y arrastra la aplicación `Ej05_Meteo` para desplegarla (o genera el `.bar`).

## 2. Preparar la carpeta del fichero
El nodo FileOutput viene con el directorio `C:\ejercicios\salida`. Crea esa carpeta o cambia la propiedad **Directorio** del nodo.

Hay una propiedad que tienes que cambiar tú en el nodo FileOutput, en la pestaña **Registros y elementos**: *Definición de registro* = `El registro es Archivo completo`. Si no, el fichero se queda en el directorio de tránsito (`mqsitransit`) sin terminarse. Está en la [documentación del nodo FileOutput](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-fileoutput-node).

## 3. Probar con Postman
1. `Import` y elige el fichero de la carpeta [postman](postman/).
2. La colección usa la variable `{{local}}` (por defecto `http://localhost:7082`). Si tu entorno de Postman ya la define, se usa la de tu entorno.
3. Lanza las peticiones; cada una lleva un test con el estado esperado.

## Cableado del flujo
`HTTP Input > Meteo_Resumen (out) > File Output > Meteo_Respuesta > HTTP Reply`, y `Meteo_Resumen (out1)` va directo a `HTTP Reply` (los errores 400 no escriben fichero). El nombre del fichero viaja en `LocalEnvironment.Destination.File.Name`, que es el valor por defecto de la propiedad *Solicitar ubicación de propiedad de nombre de archivo* del nodo.
