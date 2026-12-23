# Solución · Ejercicio 05 · Estación meteorológica

Código listo para copiar: [Meteo_Resumen.esql](Meteo_Resumen.esql)

Hay dos módulos: [Meteo_Resumen.esql](Meteo_Resumen.esql) (calcula y prepara el fichero, abajo) y [Meteo_Respuesta.esql](Meteo_Respuesta.esql) (el Compute antes del `HTTPReply`, sin probar).

```sql
CREATE COMPUTE MODULE Meteo_Resumen
	CREATE FUNCTION Main() RETURNS BOOLEAN
	BEGIN
		-- 1. Copiamos el LocalEnvironment y las propiedades
		SET OutputLocalEnvironment = InputLocalEnvironment;
		SET OutputRoot.Properties = InputRoot.Properties;

		-- 2. Traza de inicio
		CALL EscribirLog('INFO', 'Inicio del flujo Meteo_Resumen');

		-- 3. Datos generales
		DECLARE estacion CHARACTER InputRoot.JSON.Data.estacion;

		-- 4. Primera pasada: solo comprobamos. Si algo está mal, "fallo" deja de estar vacío
		DECLARE fallo CHARACTER '';
		DECLARE posicion INTEGER 1;

		-- El nombre se usa en el fichero: solo letras, números y espacios (nada de ..\ ni /)
		IF TRIM(COALESCE(estacion, '')) = '' THEN
			SET fallo = 'Falta la estacion';
		ELSEIF TRANSLATE(UPPER(estacion), 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ0123456789 ', '') <> '' THEN
			SET fallo = 'El nombre de la estacion solo admite letras, numeros y espacios';
		ELSEIF NOT EXISTS(InputRoot.JSON.Data.lecturas.Item[]) THEN
			SET fallo = 'No llega ninguna lectura';
		END IF;

		DECLARE refControl REFERENCE TO InputRoot.JSON.Data.lecturas.Item[1];
		WHILE fallo = '' AND LASTMOVE(refControl) DO
			IF refControl.temperatura IS NULL THEN
				SET fallo = 'Falta la temperatura en la lectura ' || CAST(posicion AS CHARACTER);
			ELSEIF CAST(refControl.temperatura AS DECIMAL) < -50 OR CAST(refControl.temperatura AS DECIMAL) > 60 THEN
				SET fallo = 'Temperatura imposible en la lectura ' || CAST(posicion AS CHARACTER);
			END IF;

			SET posicion = posicion + 1;
			MOVE refControl NEXTSIBLING REPEAT TYPE NAME;
		END WHILE;

		-- 5. Si hay algún fallo, respondemos 400 sin escribir el fichero
		IF fallo <> '' THEN
			SET OutputLocalEnvironment.Destination.HTTP.ReplyStatusCode = 400;
			CREATE LASTCHILD OF OutputRoot DOMAIN 'JSON';
			SET OutputRoot.JSON.Data.error = fallo;
			CALL EscribirLog('ERROR', fallo);
			PROPAGATE TO TERMINAL 'out1';
			RETURN FALSE;
		END IF;

		-- 6. Segunda pasada: ya sabemos que los datos están bien
		DECLARE refLectura REFERENCE TO InputRoot.JSON.Data.lecturas.Item[1];
		DECLARE suma DECIMAL 0;
		DECLARE maxima DECIMAL;
		DECLARE minima DECIMAL;
		SET posicion = 1;

		-- 7. Recorremos las lecturas
		WHILE LASTMOVE(refLectura) DO
			DECLARE temp DECIMAL CAST(refLectura.temperatura AS DECIMAL);

			-- 7.2 La primera lectura inicia máxima y mínima
			IF posicion = 1 THEN
				SET maxima = temp;
				SET minima = temp;
			END IF;
			IF temp > maxima THEN
				SET maxima = temp;
			END IF;
			IF temp < minima THEN
				SET minima = temp;
			END IF;

			-- 7.3 Sumamos para la media
			SET suma = suma + temp;

			-- 7.4 Clasificamos la lectura
			DECLARE clasificacion CHARACTER 'TEMPLADO';
			IF temp < 10 THEN
				SET clasificacion = 'FRIO';
			ELSEIF temp > 20 THEN
				SET clasificacion = 'CALIDO';
			END IF;

			SET OutputRoot.JSON.Data.lecturas.Item[posicion].hora = refLectura.hora;
			SET OutputRoot.JSON.Data.lecturas.Item[posicion].clasificacion = clasificacion;

			-- 7.5 Pasamos a la siguiente lectura
			SET posicion = posicion + 1;
			MOVE refLectura NEXTSIBLING REPEAT TYPE NAME;
		END WHILE;

		-- 8. Resumen final (posicion - 1 = número de lecturas)
		SET OutputRoot.JSON.Data.estacion = estacion;
		SET OutputRoot.JSON.Data.maxima = maxima;
		SET OutputRoot.JSON.Data.minima = minima;
		SET OutputRoot.JSON.Data.media = ROUND(suma / (posicion - 1), 2);

		-- 9. Nombre del fichero, sin espacios
		SET OutputLocalEnvironment.Destination.File.Name = 'resumen_' || REPLACE(estacion, ' ', '') || '.json';

		-- 10. Traza de fin
		CALL EscribirLog('INFO', 'Fin correcto. Lecturas: ' || CAST(posicion - 1 AS CHARACTER));

		RETURN TRUE;
	END;

	CREATE PROCEDURE EscribirLog(IN nivel CHARACTER, IN texto CHARACTER) BEGIN
		-- Escribe la traza en el rastreo de usuario (formato genérico, no es ningún estándar)
		LOG USER TRACE VALUES(nivel || ' - ' || texto);
	END;
END MODULE;
```

## Cableado
- Terminal `out` del Compute → FileOutput → Compute de respuesta → HTTPReply.
- Terminal `out1` del Compute → HTTPReply directamente (así los errores 400 no escriben fichero).
- El Compute tiene que tener las salidas `out` y `out1` visibles (se activan con *Terminals* en el nodo).

## Por qué así
- Primero se comprueba todo y después se calcula: así nunca queda un resultado a medias.
- El nombre de la estación se limita a letras, números y espacios para que nadie pueda escribir el fichero fuera de su carpeta.
- Los errores se responden **sin pasar por FileOutput**: no queremos ficheros con datos incorrectos.
- `RETURN FALSE` tras un `PROPAGATE` evita que el mensaje salga también por `out`.
- La primera lectura inicia `maxima` y `minima`; así no hay que inventar un valor de partida.

## Para pensar
- ¿Qué pasa si dos estaciones tienen el mismo nombre salvo mayúsculas?
- ¿Y si se recibe otra petición de la misma estación? ¿Se sobrescribe el fichero?
