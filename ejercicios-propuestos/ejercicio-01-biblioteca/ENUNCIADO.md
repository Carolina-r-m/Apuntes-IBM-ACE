# Ejercicio 01 · Biblioteca

## Objetivo
Crear un flujo que reciba una lista de libros, la **valide** y devuelva un **resumen**.

## Flujo
```
MQInput (BIBLIOTECA.ENTRADA) --> Compute --> MQOutput (BIBLIOTECA.SALIDA)
```

## Mensaje de entrada (JSON)
```json
{ "libros": { "Item": [
	{ "titulo": "Libro A", "paginas": 120 },
	{ "titulo": "Libro B", "paginas": 300 },
	{ "titulo": "Libro C", "paginas": 80 }
] } }
```

## Se pide
1. Recorrer la lista con `REFERENCE` + `WHILE` + `LASTMOVE` + `MOVE ... NEXTSIBLING`.
2. Copiar a la salida solo los libros de **más de 100 páginas**.
3. Añadir al final el campo `total` con cuántos libros se han copiado.
4. Si no llega ningún libro, o un libro **no tiene título** (o está vacío) o **no tiene páginas**, lanzar un error indicando en qué posición está.
5. Escribir una traza al empezar y otra al terminar (ver [trazas](../../06-trazas-logs/README.md)).

## Salida esperada con el ejemplo
```json
{ "resultado": { "Item": [
	{ "titulo": "Libro A", "paginas": 120 },
	{ "titulo": "Libro B", "paginas": 300 }
] }, "total": 2 }
```

## Pistas
- [Recorrer estructuras](../../05-recorrer-estructuras/README.md)
- [Manejo de errores](../../08-manejo-errores/README.md)
