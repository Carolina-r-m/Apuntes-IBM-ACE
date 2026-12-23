# Ejercicio 02 · Cine

## Objetivo
Crear un servicio HTTP que devuelva las **sesiones de un cine en una fecha**, leyendo los datos de una base de datos.

## Base de datos (inventada)
Ejecuta [base-de-datos.sql](base-de-datos.sql) en SQL Server. Crea `CINE_DEMO` con las tablas `CINES`, `PELICULAS` y `SESIONES`.

Necesitas:
- Un origen de datos ODBC llamado `ODBC_CINE_DEMO` que apunte a esa base.
- Que la cuenta con la que corre tu servidor de integración tenga permiso de lectura sobre la base.

## Flujo
```
HTTPInput (/cine/cines/*/sesiones) --> Compute --> HTTPReply
```

## Petición
```
GET http://localhost:PUERTO/cine/cines/1/sesiones?fecha=2027-01-15
```
`PUERTO` es el de tu servidor. El número de cine va en la ruta y la fecha, en el query string.

## Se pide
1. Leer el `cineId` de la ruta (tercer segmento) y la `fecha` del query string.
2. Si el número de cine no son cifras, o la `fecha` falta o no es una fecha real (`AAAA-MM-DD`), responder **400**.
3. Si el cine no existe, responder **404**.
4. Consultar las sesiones del cine en esa fecha, con el título de la película, **ordenadas por hora**.
5. Recorrer las filas con `REFERENCE` + `WHILE` + `LASTMOVE` + `MOVE ... NEXTSIBLING` y construir la respuesta.
6. Si el cine existe pero no hay sesiones ese día, responder **200** con la lista vacía y `total` 0.
7. Escribir una traza al empezar y otra al terminar (ver [trazas](../../06-trazas-logs/README.md)).

## Salida esperada: cine 1, fecha 2027-01-15
```json
{
	"cine": "Cine Luna",
	"fecha": "2027-01-15",
	"sesiones": [
		{ "pelicula": "El faro dormido",        "hora": "16:30", "sala": 1, "precio": 7.50 },
		{ "pelicula": "Aventuras en el desvan", "hora": "18:00", "sala": 2, "precio": 6.00 },
		{ "pelicula": "La ultima estacion",     "hora": "20:15", "sala": 1, "precio": 8.50 }
	],
	"total": 3
}
```
(El formato de los decimales puede variar un poco.)

## Casos para probar
| Petición | Resultado |
|---|---|
| `.../cines/1/sesiones?fecha=2027-01-15` | 200 con 3 sesiones |
| `.../cines/1/sesiones?fecha=2027-02-01` | 200 con `total` 0 |
| `.../cines/9/sesiones?fecha=2027-01-15` | 404 |
| `.../cines/1/sesiones` | 400 |
| `.../cines/abc/sesiones?fecha=2027-01-15` | 400 |
| `.../cines/1/sesiones?fecha=2027-13-45` | 400 |

## Pistas
- Parámetros de la URL en el `LocalEnvironment`: [documentación del nodo HTTPInput](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-httpinput-node) (`HTTP.Input.Path` y `HTTP.Input.QueryString`).
- [Recorrer estructuras](../../05-recorrer-estructuras/README.md)
