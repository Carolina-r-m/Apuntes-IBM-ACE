# Ejercicio 04 · Gimnasio

## Objetivo
Crear un servicio HTTP que **dé de alta a un socio** de un gimnasio en una base de datos, validando los datos y respondiendo con el código de estado adecuado.

## Base de datos (inventada)
Ejecuta [base-de-datos.sql](base-de-datos.sql) en SQL Server. Crea `GIMNASIO_DEMO` con la tabla `SOCIOS` y tres socios de ejemplo.

Necesitas:
- Un origen de datos ODBC llamado `ODBC_GIMNASIO_DEMO`.
- Que la cuenta del servidor de integración tenga permiso de **lectura y escritura** sobre la base.

## Flujo
```
HTTPInput (/gimnasio/socios) --> Compute --> HTTPReply
```

## Petición
```
POST http://localhost:PUERTO/gimnasio/socios
Content-Type: application/json
```
```json
{ "dni": "44444444D", "nombre": "Ana Nueva", "email": "ana@ejemplo.test", "plan": "PREMIUM" }
```

## Se pide
1. Comprobar que vienen los cuatro campos y no están vacíos. Si falta alguno: **400**, diciendo cuál. Además, el `dni` son 8 cifras y una letra, y `nombre` y `email` no pueden pasar del tamaño de su columna.
2. Comprobar que el `plan` es `BASICO` o `PREMIUM`. Si no: **400**.
3. Comprobar que el `email` contiene una `@` (función `CONTAINS`) y tiene la forma `algo@algo.algo`. Si no: **400**.
4. Comprobar si ya existe un socio con ese `dni`. Si existe: **409**.
5. Si todo está bien, insertar el socio y responder **201** con un mensaje.
6. Escribir una traza al empezar y otra al terminar (ver [trazas](../../06-trazas-logs/README.md)).

## Respuestas esperadas
| Caso | Estado | Mensaje |
|---|---|---|
| Alta correcta | 201 | `Socio Ana Nueva dado de alta correctamente` |
| Falta el email | 400 | `Falta el campo email` |
| Plan `ORO` | 400 | `El plan debe ser BASICO o PREMIUM` |
| Email sin `@` | 400 | `El email no es valido` |
| DNI `123` | 400 | `El DNI no es valido` |
| DNI `11111111A` (ya existe) | 409 | `Ya existe un socio con el DNI 11111111A` |

## Pistas
- Función `CONTAINS`: [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=functions-contains-function)
- Para el cuerpo en JSON, `InputRoot.JSON.Data` (la petición lleva `Content-Type: application/json`).
- [Manejo de errores](../../08-manejo-errores/README.md)
