# Ejercicio 05 · Estación meteorológica

## Objetivo
Recibir por HTTP las **lecturas de temperatura** de una estación inventada, calcular un resumen y **guardarlo en un fichero**, respondiendo al cliente.

## Flujo
```
HTTPInput (/meteo/lecturas) --> Compute --> FileOutput --> Compute (respuesta) --> HTTPReply
```
> Si no recuerdas cómo se usa FileOutput, repasa [03-file](../../03-file/README.md).

## Petición
```
POST http://localhost:PUERTO/meteo/lecturas
Content-Type: application/json
```
```json
{
	"estacion": "Estacion Norte",
	"lecturas": [
		{ "hora": "08:00", "temperatura": 6.5 },
		{ "hora": "12:00", "temperatura": 14.0 },
		{ "hora": "16:00", "temperatura": 17.5 },
		{ "hora": "20:00", "temperatura": 9.0 }
	]
}
```

## Se pide
1. Recorrer las lecturas con `REFERENCE` + `WHILE` + `LASTMOVE` + `MOVE ... NEXTSIBLING`.
2. Calcular la temperatura **máxima**, la **mínima** y la **media**.
3. Marcar cada lectura como `FRIO` (menos de 10), `TEMPLADO` (de 10 a 20) o `CALIDO` (más de 20).
4. Si falta `estacion`, tiene caracteres que no sean letras, números o espacios, o la lista está vacía, responder **400**. El nombre se usa para el fichero, así que no puede llevar rutas.
5. Si una lectura no tiene `temperatura`, o está fuera de -50 a 60, responder **400** indicando la posición. Se comprueba todo **antes** de calcular.
6. Guardar el resumen en un fichero con el nombre `resumen_<estacion>.json` (sin espacios).
7. Responder **200** con el resumen.
8. Escribir una traza al empezar y otra al terminar (ver [trazas](../../06-trazas-logs/README.md)).

## Salida esperada con el ejemplo
```json
{
	"estacion": "Estacion Norte",
	"maxima": 17.5,
	"minima": 6.5,
	"media": 11.75,
	"lecturas": [
		{ "hora": "08:00", "clasificacion": "FRIO" },
		{ "hora": "12:00", "clasificacion": "TEMPLADO" },
		{ "hora": "16:00", "clasificacion": "TEMPLADO" },
		{ "hora": "20:00", "clasificacion": "FRIO" }
	]
}
```

## Pistas
- Nombre del fichero: guarda el nombre en `OutputLocalEnvironment.Destination.File.Name` ([documentación del nodo FileOutput](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-fileoutput-node)).
- Quitar espacios: función `REPLACE` ([documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=functions-replace-function)).
- [Recorrer estructuras](../../05-recorrer-estructuras/README.md)
