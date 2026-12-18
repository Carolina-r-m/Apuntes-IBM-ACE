# 04 · Nodo Compute y ESQL básico

## La idea
El nodo **Compute** permite transformar el mensaje con código **ESQL**. Se parte de `InputRoot` (lo que entra) y se construye `OutputRoot` (lo que sale).

[Documentación del nodo Compute](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-compute-node)

## Sentencias que más uso
| Sentencia | Para qué | Documentación |
|---|---|---|
| `DECLARE` | Crear una variable | [DECLARE](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-declare-statement) |
| `SET` | Asignar un valor | [SET](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-set-statement) |
| `IF` | Decidir | [IF](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-if-statement) |
| `WHILE` | Repetir | [WHILE](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-while-statement) |
| `CALL` | Llamar a un procedimiento | [CALL](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-call-statement) |
| `CREATE PROCEDURE` | Definir un procedimiento | [CREATE PROCEDURE](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-create-procedure-statement) |
| `CREATE FUNCTION` | Definir una función | [CREATE FUNCTION](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-create-function-statement) |

## Plantilla de módulo
```sql
CREATE COMPUTE MODULE Ejemplo_Compute
	CREATE FUNCTION Main() RETURNS BOOLEAN
	BEGIN
		-- 1. Copiamos las cabeceras del mensaje de entrada
		CALL CopyMessageHeaders();

		-- 2. Copiamos el cuerpo tal cual (aquí iría la transformación)
		SET OutputRoot.JSON.Data = InputRoot.JSON.Data;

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

`CARDINALITY` devuelve cuántos elementos hay: [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=functions-cardinality-function).

## Apuntes
- Copiar las cabeceras (`CopyMessageHeaders`) es el primer paso de casi todos los Compute.
- Prefiero declarar variables con nombres claros (`refEntrada`, `contador`) a abreviaturas.
