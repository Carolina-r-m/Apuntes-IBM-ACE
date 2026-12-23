# Cómo probar este ejercicio

> **Sin probar.** Estos proyectos los he generado a mano a partir de la estructura de proyectos reales de ACE, pero no se han abierto en un Toolkit ni desplegado. Si el Toolkit marca algún error al importar, repasa las propiedades de los nodos (están indicadas abajo).

## 1. Importar en el Toolkit
1. `File > Import > General > Existing Projects into Workspace`.
2. Elige **Select archive file** y el zip `Ej02_Cine.zip`.
3. Marca el proyecto `Ej02_Cine` y pulsa **Finish**.
4. Crea (o usa) un servidor de integración y arrastra la aplicación `Ej02_Cine` para desplegarla (o genera el `.bar`).

## 2. Base de datos
1. En SSMS, ejecuta [base-de-datos.sql](base-de-datos.sql) entero (F5). Al final debe devolver los conteos esperados.
2. Crea un origen de datos ODBC de sistema llamado `ODBC_CINE_DEMO` que apunte a la base `CINE_DEMO`.
3. La cuenta con la que corre el servidor de integración necesita permiso sobre la base. Si sale el error 916 (`NT AUTHORITY\SYSTEM`), dale acceso a esa cuenta en `CINE_DEMO`.

## 3. Probar con Postman
1. `Import` y elige el fichero de la carpeta [postman](postman/).
2. La colección usa la variable `{{local}}` (por defecto `http://localhost:7082`). Si tu entorno de Postman ya la define, se usa la de tu entorno.
3. Lanza las peticiones; cada una lleva un test con el estado esperado.

## Propiedades de los nodos
- **HTTP Input**: *Path suffix* `/cine/cines/*/sesiones`, activada *Parse query string*.
- **Compute**: modo `destinationAndMessage`.
