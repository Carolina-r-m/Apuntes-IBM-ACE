# 08 · Manejo de errores

## La idea
Un flujo puede fallar: llega un mensaje sin un campo obligatorio, un servicio no responde, no se encuentra un fichero... Manejar errores es **decidir qué hacer cuando algo sale mal** en vez de dejar que el flujo se rompa sin explicación.

## Dos situaciones distintas
1. **Error de datos (lo detecto yo):** compruebo con un `IF` y lanzo un error propio con `THROW`.
2. **Error inesperado (lo lanza el sistema):** lo recojo con un manejador o con el camino de fallo del nodo.

## 1. Detectar y lanzar un error propio
Sentencia `THROW`: [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-throw-statement)

```sql
CREATE COMPUTE MODULE Validar_Compute
	CREATE FUNCTION Main() RETURNS BOOLEAN
	BEGIN
		-- 1. Copiamos las cabeceras del mensaje de entrada
		CALL CopyMessageHeaders();

		-- 2. Nos colocamos en el primer libro de la lista
		DECLARE refEntrada REFERENCE TO InputRoot.JSON.Data.libros.Item[1];

		-- 3. Variable para ir numerando los libros
		DECLARE posicion INTEGER 1;

		-- 4. Recorremos la lista
		WHILE LASTMOVE(refEntrada) DO
			-- 4.1 Si falta el título, lanzamos un error propio
			IF refEntrada.titulo IS NULL THEN
				THROW USER EXCEPTION MESSAGE 2951 VALUES('Falta el titulo en el libro ' || CAST(posicion AS CHARACTER));
			END IF;

			-- 4.2 Pasamos al siguiente libro
			SET posicion = posicion + 1;
			MOVE refEntrada NEXTSIBLING REPEAT TYPE NAME;
		END WHILE;

		-- 5. Si no hubo errores, copiamos el cuerpo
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

> El número `2951` es el de un mensaje genérico de IBM que muestra el texto que le pasas. Compruébalo en la documentación de `THROW` antes de usarlo.

## 2. Recoger un error inesperado
- Sentencia `DECLARE HANDLER`: [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-declare-handler-statement)
- Sentencia `RESIGNAL` (volver a lanzar el error): [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-resignal-statement)
- Nodo `TryCatch` (separa el camino normal del camino de error): [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-trycatch-node)
- Nodo `Throw` (lanza un error desde el propio flujo): [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-throw-node)

## Qué hacer cuando hay error
1. **Dejar una traza** del error (ver [06-trazas-logs](../06-trazas-logs/README.md)).
2. **Responder con claridad**: en HTTP, devolver un código y un mensaje; en MQ, enviar el mensaje a una cola de errores.
3. **No perder el mensaje original.**

## Apuntes
- Primero valido los datos y después los proceso.
- Los mensajes de error deben decir **qué** falta y **dónde** (por ejemplo, la posición en la lista).
- Los nodos `TryCatch` y `Throw` pueden no haberse visto aún en la formación: úsalos solo si ya los tienes.
