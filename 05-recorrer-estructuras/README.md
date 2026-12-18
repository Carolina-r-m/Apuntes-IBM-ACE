# 05 · Recorrer estructuras con REFERENCE + WHILE

## La idea
Para tratar una lista elemento a elemento: me coloco en el **primero** con una `REFERENCE`, repito mientras el último movimiento haya funcionado (`LASTMOVE`) y paso al **siguiente hermano** (`MOVE ... NEXTSIBLING`).

- [DECLARE (incluye `REFERENCE TO`)](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-declare-statement)
- [WHILE](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-while-statement)
- [LASTMOVE](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=functions-lastmove-function)
- [MOVE](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-move-statement)

## Ejemplo inventado
Entrada (JSON):
```json
{ "libros": { "Item": [
	{ "titulo": "Libro A", "paginas": 120 },
	{ "titulo": "Libro B", "paginas": 300 }
] } }
```
Objetivo: copiar cada libro a la salida y contar cuántos hay.

```sql
CREATE COMPUTE MODULE Libros_Compute
	CREATE FUNCTION Main() RETURNS BOOLEAN
	BEGIN
		-- 1. Copiamos las cabeceras del mensaje de entrada
		CALL CopyMessageHeaders();

		-- 2. Nos colocamos en el primer elemento de la lista
		DECLARE refEntrada REFERENCE TO InputRoot.JSON.Data.libros.Item[1];

		-- 3. Variables auxiliares
		DECLARE contador INTEGER 1;

		-- 4. Recorremos la lista elemento a elemento
		WHILE LASTMOVE(refEntrada) DO
			-- 4.1 Copiamos los campos del elemento actual
			SET OutputRoot.JSON.Data.resultado.Item[contador].titulo  = refEntrada.titulo;
			SET OutputRoot.JSON.Data.resultado.Item[contador].paginas = refEntrada.paginas;

			-- 4.2 Aumentamos el contador
			SET contador = contador + 1;

			-- 4.3 Pasamos al siguiente elemento
			MOVE refEntrada NEXTSIBLING REPEAT TYPE NAME;
		END WHILE;

		-- 5. Guardamos cuántos elementos se han copiado
		SET OutputRoot.JSON.Data.total = contador - 1;

		RETURN TRUE;
	END;

	CREATE PROCEDURE CopyMessageHeaders() BEGIN
		DECLARE I INTEGER 1;
		DECLARE J INTEGER;
		SET J = CARDINALITY(InputRoot.*[]);
		WHILE I < J DO
			SET OutputRoot.*[I] = InputRoot.*[I];
			SET I = I + 1;
		END WHILE;
	END;
END MODULE;
```

## Por qué así
- Si la lista está vacía, `LASTMOVE` es falso desde el principio y el `WHILE` no entra: no hay que controlar ese caso aparte.
- `REPEAT TYPE NAME` hace que el siguiente hermano tenga el mismo tipo y nombre (`Item`).
- Se ve cada paso: es fácil de explicar y de depurar.
