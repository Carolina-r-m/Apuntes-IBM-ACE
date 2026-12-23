# Ejercicio 03 · Cafetería

## Objetivo
Crear un flujo que reciba un **pedido de una cafetería** por cola, calcule el importe de cada línea y el total, y aplique un descuento si el pedido es grande.

## Flujo
```
MQInput (CAFETERIA.PEDIDOS) --> Compute --> MQOutput (CAFETERIA.RESUMEN)
```

## Mensaje de entrada (JSON)
```json
{
	"pedido": {
		"mesa": 4,
		"lineas": [
			{ "producto": "Cafe con leche",      "cantidad": 2, "precio": 1.50 },
			{ "producto": "Tostada con tomate",  "cantidad": 1, "precio": 2.80 },
			{ "producto": "Zumo de naranja",     "cantidad": 3, "precio": 3.20 },
			{ "producto": "Tarta de queso",      "cantidad": 2, "precio": 4.50 }
		]
	}
}
```
> En el árbol de mensajes de ACE, cada elemento de un array JSON se llama `Item`. Por eso en ESQL se accede como `pedido.lineas.Item[1]`.

## Se pide
1. Recorrer las líneas con `REFERENCE` + `WHILE` + `LASTMOVE` + `MOVE ... NEXTSIBLING`.
2. Para cada línea calcular el **subtotal** (`cantidad` por `precio`) y copiarlo a la salida.
3. Sumar todos los subtotales en `total`.
4. Si el `total` es **20 o más**, aplicar un **10 % de descuento**. El importe final va en `totalFinal`.
5. Lanzar un error si:
   - falta la `mesa`,
   - el pedido no tiene líneas,
   - a una línea le falta `producto`, `cantidad` o `precio`,
   - la `cantidad` no es un entero mayor que 0, o el `precio` no es mayor que 0 (indicando siempre la posición).
6. Escribir una traza al empezar y otra al terminar (ver [trazas](../../06-trazas-logs/README.md)).

## Salida esperada con el ejemplo
```json
{
	"mesa": 4,
	"lineas": [
		{ "producto": "Cafe con leche",     "subtotal": 3.00 },
		{ "producto": "Tostada con tomate", "subtotal": 2.80 },
		{ "producto": "Zumo de naranja",    "subtotal": 9.60 },
		{ "producto": "Tarta de queso",     "subtotal": 9.00 }
	],
	"total": 24.40,
	"descuento": 2.44,
	"totalFinal": 21.96
}
```

## Para probar también
Un pedido de un solo `Cafe con leche` (2 x 1.50) debe dar `total` 3.00, `descuento` 0 y `totalFinal` 3.00.

## Pistas
- [Recorrer estructuras](../../05-recorrer-estructuras/README.md)
- [Manejo de errores](../../08-manejo-errores/README.md)
- Función `ROUND`: [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=functions-round-function)
