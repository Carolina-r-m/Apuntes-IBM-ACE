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

		-- 4. Si falta la estación o no hay lecturas, respondemos 400
		IF estacion IS NULL OR NOT EXISTS(InputRoot.JSON.Data.lecturas.Item[]) THEN
			SET OutputLocalEnvironment.Destination.HTTP.ReplyStatusCode = 400;
			CREATE LASTCHILD OF OutputRoot DOMAIN 'JSON';
			SET OutputRoot.JSON.Data.error = 'Falta la estacion o la lista de lecturas';
			CALL EscribirLog('ERROR', 'Peticion incorrecta');
			-- Este camino no escribe fichero: lo sacamos por el terminal "alternate"
			PROPAGATE TO TERMINAL 'out1';
			RETURN FALSE;
		END IF;

		-- 5. Nos colocamos en la primera lectura
		DECLARE refLectura REFERENCE TO InputRoot.JSON.Data.lecturas.Item[1];

		-- 6. Variables para el resumen
		DECLARE posicion INTEGER 1;
		DECLARE suma DECIMAL 0;
		DECLARE maxima DECIMAL;
		DECLARE minima DECIMAL;

		-- 7. Recorremos las lecturas
		WHILE LASTMOVE(refLectura) DO
			-- 7.1 Sin temperatura no podemos calcular: error 400 con la posición
			IF refLectura.temperatura IS NULL THEN
				SET OutputLocalEnvironment.Destination.HTTP.ReplyStatusCode = 400;
				CREATE LASTCHILD OF OutputRoot DOMAIN 'JSON';
				SET OutputRoot.JSON.Data.error = 'Falta la temperatura en la lectura ' || CAST(posicion AS CHARACTER);
				CALL EscribirLog('ERROR', 'Falta la temperatura en la lectura ' || CAST(posicion AS CHARACTER));
				PROPAGATE TO TERMINAL 'out1';
				RETURN FALSE;
			END IF;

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
		-- Prepara el texto de la traza (formato genérico, no es ningún estándar)
		SET Environment.Log.Texto = nivel || ' - ' || texto;
	END;
END MODULE;
```

## Cableado
- Terminal `out` del Compute → FileOutput → Compute de respuesta → HTTPReply.
- Terminal `out1` del Compute → HTTPReply directamente (así los errores 400 no escriben fichero).
- El Compute tiene que tener las salidas `out` y `out1` visibles (se activan con *Terminals* en el nodo).

## Por qué así
- Los errores se responden **sin pasar por FileOutput**: no queremos ficheros con datos incorrectos.
- `RETURN FALSE` tras un `PROPAGATE` evita que el mensaje salga también por `out`.
- La primera lectura inicia `maxima` y `minima`; así no hay que inventar un valor de partida.

## Para pensar
- ¿Qué pasa si dos estaciones tienen el mismo nombre salvo mayúsculas?
- ¿Y si se recibe otra petición de la misma estación? ¿Se sobrescribe el fichero?
