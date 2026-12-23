# Solución · Ejercicio 04 · Gimnasio

Código listo para copiar: [Gimnasio_Alta.esql](Gimnasio_Alta.esql)

```sql
CREATE COMPUTE MODULE Gimnasio_Alta
	CREATE FUNCTION Main() RETURNS BOOLEAN
	BEGIN
		-- 1. Copiamos el LocalEnvironment para que HTTPReply sepa a quién responder
		SET OutputLocalEnvironment = InputLocalEnvironment;
		SET OutputRoot.Properties = InputRoot.Properties;

		-- 2. Traza de inicio
		CALL EscribirLog('INFO', 'Inicio del flujo Gimnasio_Alta');

		-- 3. Leemos los datos del cuerpo
		-- Quitamos espacios de los extremos; DNI y plan, además, en mayúsculas
		DECLARE dni CHARACTER UPPER(TRIM(InputRoot.JSON.Data.dni));
		DECLARE nombre CHARACTER TRIM(InputRoot.JSON.Data.nombre);
		DECLARE email CHARACTER TRIM(InputRoot.JSON.Data.email);
		DECLARE tipoPlan CHARACTER UPPER(TRIM(InputRoot.JSON.Data.plan));

		-- 4. Resultado: si todo va bien se queda así
		DECLARE codigo CHARACTER 'OK';
		DECLARE mensaje CHARACTER 'Socio ' || COALESCE(nombre, '') || ' dado de alta correctamente';
		DECLARE estado INTEGER 201;

		-- 5. Validaciones, de la más básica a la más cara (la BD va la última)
		IF COALESCE(dni, '') = '' THEN
			SET codigo = 'E001'; SET estado = 400; SET mensaje = 'Falta el campo dni';
		ELSEIF COALESCE(nombre, '') = '' THEN
			SET codigo = 'E001'; SET estado = 400; SET mensaje = 'Falta el campo nombre';
		ELSEIF COALESCE(email, '') = '' THEN
			SET codigo = 'E001'; SET estado = 400; SET mensaje = 'Falta el campo email';
		ELSEIF COALESCE(tipoPlan, '') = '' THEN
			SET codigo = 'E001'; SET estado = 400; SET mensaje = 'Falta el campo plan';
		ELSEIF LENGTH(dni) <> 9 OR TRANSLATE(SUBSTRING(dni FROM 1 FOR 8), '0123456789', '') <> ''
				OR TRANSLATE(SUBSTRING(dni FROM 9 FOR 1), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', '') <> '' THEN
			SET codigo = 'E005'; SET estado = 400; SET mensaje = 'El DNI no es valido';
		ELSEIF LENGTH(nombre) > 60 OR LENGTH(email) > 80 THEN
			-- Son los tamaños de las columnas: si no, fallaría la base de datos
			SET codigo = 'E006'; SET estado = 400; SET mensaje = 'El nombre o el email son demasiado largos';
		ELSEIF tipoPlan <> 'BASICO' AND tipoPlan <> 'PREMIUM' THEN
			SET codigo = 'E002'; SET estado = 400; SET mensaje = 'El plan debe ser BASICO o PREMIUM';
		ELSEIF NOT CONTAINS(email, '@') OR email NOT LIKE '_%@_%._%' THEN
			SET codigo = 'E003'; SET estado = 400; SET mensaje = 'El email no es valido';
		ELSE
			-- 6. Miramos si ya existe un socio con ese DNI
			CONSULTA_SOCIO : BEGIN ATOMIC
				SET Environment.Socio.Fila[] =
					PASSTHRU('SELECT ID AS id FROM GIMNASIO_DEMO.dbo.SOCIOS WHERE DNI = ?'
					TO Database.{'ODBC_GIMNASIO_DEMO'}
					VALUES(dni));
				COMMIT Database.{'ODBC_GIMNASIO_DEMO'};
			END CONSULTA_SOCIO;

			IF EXISTS(Environment.Socio.Fila.id[]) THEN
				SET codigo = 'E004';
				SET estado = 409;
				SET mensaje = 'Ya existe un socio con el DNI ' || dni;
			ELSE
				-- 7. No existe: lo insertamos
				ALTA_SOCIO : BEGIN ATOMIC
					PASSTHRU 'INSERT INTO GIMNASIO_DEMO.dbo.SOCIOS (DNI, NOMBRE, EMAIL, TIPO_PLAN) VALUES (?, ?, ?, ?)'
						TO Database.{'ODBC_GIMNASIO_DEMO'}
						VALUES(dni, nombre, email, tipoPlan);
					COMMIT Database.{'ODBC_GIMNASIO_DEMO'};
				END ALTA_SOCIO;
			END IF;
		END IF;

		-- 8. Escribimos la respuesta una sola vez
		SET OutputLocalEnvironment.Destination.HTTP.ReplyStatusCode = estado;
		CREATE LASTCHILD OF OutputRoot DOMAIN 'JSON';
		IF codigo = 'OK' THEN
			SET OutputRoot.JSON.Data.resultado = mensaje;
		ELSE
			SET OutputRoot.JSON.Data.error.codigo = codigo;
			SET OutputRoot.JSON.Data.error.descripcion = mensaje;
		END IF;

		-- 9. Traza de fin
		CALL EscribirLog('INFO', 'Fin del flujo Gimnasio_Alta. Estado ' || CAST(estado AS CHARACTER));

		RETURN TRUE;
	END;

	CREATE PROCEDURE EscribirLog(IN nivel CHARACTER, IN texto CHARACTER) BEGIN
		-- Escribe la traza en el rastreo de usuario (formato genérico, no es ningún estándar)
		LOG USER TRACE VALUES(nivel || ' - ' || texto);
	END;
END MODULE;
```

## Por qué así
- Cada validación cambia solo `codigo`, `estado` y `mensaje`. La respuesta se escribe una vez al final.
- Se valida primero lo que no cuesta nada (campos y formato) y se deja para el final la consulta a la base de datos.
- El `INSERT` va en su propio bloque con un `COMMIT`: o se guarda el socio o no se guarda nada.
- La traza **no** guarda el DNI ni el email, porque son datos personales.

## Para pensar
- ¿Qué pasaría si dos peticiones con el mismo DNI llegan a la vez? ¿Qué te protege en la base de datos? (Mira la restricción `UNIQUE` del script.)
- ¿Qué cambiarías para devolver también el `id` del socio nuevo?
