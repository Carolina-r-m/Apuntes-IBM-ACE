# Solución · Ejercicio 02 · Cine

Código listo para copiar: [Cine_Sesiones.esql](Cine_Sesiones.esql)

```sql
CREATE COMPUTE MODULE Cine_Sesiones
	CREATE FUNCTION Main() RETURNS BOOLEAN
	BEGIN
		-- 1. Copiamos el LocalEnvironment para que HTTPReply sepa a quién responder
		SET OutputLocalEnvironment = InputLocalEnvironment;
		SET OutputRoot.Properties = InputRoot.Properties;

		-- 2. Datos de la URL: /cine/cines/{cineId}/sesiones?fecha=AAAA-MM-DD
		DECLARE cineId CHARACTER InputLocalEnvironment.HTTP.Input.Path.Segment[3];
		DECLARE fecha CHARACTER InputLocalEnvironment.HTTP.Input.QueryString.fecha;

		-- 3. Resultado: si todo va bien se queda así
		DECLARE codigo CHARACTER 'OK';
		DECLARE mensaje CHARACTER 'Consulta realizada correctamente';
		DECLARE estado INTEGER 200;
		DECLARE total INTEGER 0;

		-- 4. Traza de inicio
		CALL EscribirLog('INFO', 'Inicio del flujo Cine_Sesiones');

		-- 5. Comprobamos que la fecha existe de verdad (2027-13-45 no vale)
		DECLARE fechaValida INTEGER 0;
		IF LENGTH(COALESCE(fecha, '')) = 10 THEN
			CONSULTA_FECHA : BEGIN ATOMIC
				SET Environment.Fecha.Fila[] =
					PASSTHRU('SELECT CASE WHEN TRY_CONVERT(date, ?, 23) IS NULL THEN 0 ELSE 1 END AS valida'
					TO Database.{'ODBC_CINE_DEMO'}
					VALUES(fecha));
				COMMIT Database.{'ODBC_CINE_DEMO'};
			END CONSULTA_FECHA;
			SET fechaValida = Environment.Fecha.Fila[1].valida;
		END IF;

		-- El número de cine solo puede tener cifras (y no demasiadas)
		IF COALESCE(cineId, '') = '' OR LENGTH(cineId) > 9 OR TRANSLATE(cineId, '0123456789', '') <> '' THEN
			SET codigo = 'E003';
			SET estado = 400;
			SET mensaje = 'El numero de cine no es valido';
		ELSEIF fechaValida = 0 THEN
			SET codigo = 'E001';
			SET estado = 400;
			SET mensaje = 'Hay que indicar una fecha valida con el formato AAAA-MM-DD';
		ELSE
			-- 6. Comprobamos que el cine existe
			CONSULTA_CINE : BEGIN ATOMIC
				SET Environment.Cine.Fila[] =
					PASSTHRU('SELECT NOMBRE AS nombre FROM CINE_DEMO.dbo.CINES WHERE ID = ?'
					TO Database.{'ODBC_CINE_DEMO'}
					VALUES(cineId));
				COMMIT Database.{'ODBC_CINE_DEMO'};
			END CONSULTA_CINE;

			IF NOT EXISTS(Environment.Cine.Fila.nombre[]) THEN
				SET codigo = 'E002';
				SET estado = 404;
				SET mensaje = 'No existe el cine ' || cineId;
			ELSE
				-- 7. Buscamos las sesiones de ese cine y ese día, con el título de la película
				CONSULTA_SESIONES : BEGIN ATOMIC
					SET Environment.Sesion.Fila[] =
						PASSTHRU('SELECT p.TITULO AS pelicula, s.HORA AS hora, s.SALA AS sala, s.PRECIO AS precio
						    FROM CINE_DEMO.dbo.SESIONES s
						      INNER JOIN CINE_DEMO.dbo.PELICULAS p ON p.ID = s.PELICULA_ID
						        WHERE s.CINE_ID = ? AND s.FECHA = CAST(? AS DATE)
						          ORDER BY s.HORA'
						TO Database.{'ODBC_CINE_DEMO'}
						VALUES(cineId, fecha));
					COMMIT Database.{'ODBC_CINE_DEMO'};
				END CONSULTA_SESIONES;
			END IF;
		END IF;

		-- 8. Escribimos la respuesta una sola vez
		SET OutputLocalEnvironment.Destination.HTTP.ReplyStatusCode = estado;
		CREATE LASTCHILD OF OutputRoot DOMAIN 'JSON';

		IF codigo = 'OK' THEN
			SET OutputRoot.JSON.Data.cine = Environment.Cine.Fila[1].nombre;
			SET OutputRoot.JSON.Data.fecha = fecha;

			-- 8.1 Nos colocamos en la primera sesión
			DECLARE refFila REFERENCE TO Environment.Sesion.Fila[1];

			-- 8.2 Recorremos las sesiones una a una
			WHILE LASTMOVE(refFila) DO
				SET total = total + 1;
				SET OutputRoot.JSON.Data.sesiones.Item[total].pelicula = refFila.pelicula;
				SET OutputRoot.JSON.Data.sesiones.Item[total].hora = refFila.hora;
				SET OutputRoot.JSON.Data.sesiones.Item[total].sala = refFila.sala;
				SET OutputRoot.JSON.Data.sesiones.Item[total].precio = refFila.precio;

				-- pasamos a la siguiente sesión
				MOVE refFila NEXTSIBLING REPEAT TYPE NAME;
			END WHILE;

			SET OutputRoot.JSON.Data.total = total;
		ELSE
			SET OutputRoot.JSON.Data.error.codigo = codigo;
			SET OutputRoot.JSON.Data.error.descripcion = mensaje;
		END IF;

		-- 9. Traza de fin
		CALL EscribirLog('INFO', 'Fin del flujo Cine_Sesiones. Estado ' || CAST(estado AS CHARACTER));

		RETURN TRUE;
	END;

	CREATE PROCEDURE EscribirLog(IN nivel CHARACTER, IN texto CHARACTER) BEGIN
		-- Escribe la traza en el rastreo de usuario (formato genérico, no es ningún estándar)
		LOG USER TRACE VALUES(nivel || ' - ' || texto);
	END;
END MODULE;
```

## Por qué así
- La respuesta se escribe **una sola vez** al final, y antes solo se rellenan `codigo`, `mensaje` y `estado`. Así es fácil ver qué devuelve cada caso.
- Si no hay sesiones, `Environment.Sesion.Fila[1]` no existe: `LASTMOVE` es falso y el `WHILE` no entra, así que el `total` se queda en 0.
- Se comprueba primero si el cine existe para distinguir "cine inexistente" (404) de "sin sesiones ese día" (200).

## Para pensar
- ¿Cómo devolverías un error claro si la base de datos está parada?
- ¿Qué cambiarías para aceptar la fecha también en formato `DD/MM/AAAA`?
