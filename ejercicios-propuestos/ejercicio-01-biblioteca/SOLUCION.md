# Solución · Ejercicio 01 · Biblioteca

Código listo para copiar: [Biblioteca_Compute.esql](Biblioteca_Compute.esql)

```sql
CREATE COMPUTE MODULE Biblioteca_Compute
	CREATE FUNCTION Main() RETURNS BOOLEAN
	BEGIN
		-- 1. Copiamos las cabeceras del mensaje de entrada
		CALL CopyMessageHeaders();

		-- 2. Traza de inicio
		CALL EscribirLog('INFO', 'Inicio del flujo Biblioteca');

		-- 3. Nos colocamos en el primer libro de la lista
		DECLARE refEntrada REFERENCE TO InputRoot.JSON.Data.libros.Item[1];

		-- 4. Variables auxiliares
		DECLARE posicion INTEGER 1;  -- posición del libro en la entrada
		DECLARE copiados INTEGER 0;  -- libros que pasan el filtro

		-- 5. Recorremos la lista libro a libro
		WHILE LASTMOVE(refEntrada) DO
			-- 5.1 Si falta el título, lanzamos un error con la posición
			IF refEntrada.titulo IS NULL THEN
				CALL EscribirLog('ERROR', 'Falta el titulo en el libro ' || CAST(posicion AS CHARACTER));
				THROW USER EXCEPTION MESSAGE 2951 VALUES('Falta el titulo en el libro ' || CAST(posicion AS CHARACTER));
			END IF;

			-- 5.2 Si tiene más de 100 páginas, lo copiamos
			IF refEntrada.paginas > 100 THEN
				SET copiados = copiados + 1;
				SET OutputRoot.JSON.Data.resultado.Item[copiados].titulo  = refEntrada.titulo;
				SET OutputRoot.JSON.Data.resultado.Item[copiados].paginas = refEntrada.paginas;
			END IF;

			-- 5.3 Pasamos al siguiente libro
			SET posicion = posicion + 1;
			MOVE refEntrada NEXTSIBLING REPEAT TYPE NAME;
		END WHILE;

		-- 6. Guardamos el total
		SET OutputRoot.JSON.Data.total = copiados;

		-- 7. Traza de fin
		CALL EscribirLog('INFO', 'Fin correcto. Libros copiados: ' || CAST(copiados AS CHARACTER));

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

	CREATE PROCEDURE EscribirLog(IN nivel CHARACTER, IN texto CHARACTER) BEGIN
		-- Prepara el texto de la traza (formato genérico, no es ningún estándar)
		SET Environment.Log.Texto = nivel || ' - ' || texto;
	END;
END MODULE;
```

## Por qué así
- El error se lanza **al detectar el problema**, con la posición del libro, para saber qué dato corregir.
- Si el título falta, el flujo se detiene y no se escribe un resultado a medias.
- Cada paso está comentado para poder explicarlo línea a línea.
