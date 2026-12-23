# Solución · Ejercicio 03 · Cafetería

Código listo para copiar: [Cafeteria_Pedido.esql](Cafeteria_Pedido.esql)

```sql
CREATE COMPUTE MODULE Cafeteria_Pedido
	CREATE FUNCTION Main() RETURNS BOOLEAN
	BEGIN
		-- 1. Copiamos las cabeceras del mensaje de entrada
		CALL CopyMessageHeaders();

		-- 2. Traza de inicio
		CALL EscribirLog('INFO', 'Inicio del flujo Cafeteria_Pedido');

		-- 3. Comprobamos los datos generales del pedido
		IF InputRoot.JSON.Data.pedido.mesa IS NULL THEN
			THROW USER EXCEPTION MESSAGE 2951 VALUES('Falta el numero de mesa');
		END IF;
		IF NOT EXISTS(InputRoot.JSON.Data.pedido.lineas.Item[]) THEN
			THROW USER EXCEPTION MESSAGE 2951 VALUES('El pedido no tiene lineas');
		END IF;

		-- 4. Nos colocamos en la primera línea
		DECLARE refLinea REFERENCE TO InputRoot.JSON.Data.pedido.lineas.Item[1];

		-- 5. Variables auxiliares
		DECLARE posicion INTEGER 1;       -- posición de la línea en el pedido
		DECLARE total DECIMAL 0;          -- suma de los subtotales
		DECLARE descuento DECIMAL 0;      -- descuento que se aplica

		-- 6. Recorremos las líneas una a una
		WHILE LASTMOVE(refLinea) DO
			-- 6.1 Si falta algún dato de la línea, error con la posición
			IF refLinea.producto IS NULL OR refLinea.cantidad IS NULL OR refLinea.precio IS NULL THEN
				THROW USER EXCEPTION MESSAGE 2951 VALUES('Faltan datos en la linea ' || CAST(posicion AS CHARACTER));
			END IF;

			-- 6.2 Pasamos los datos a números
			DECLARE cantidad DECIMAL CAST(refLinea.cantidad AS DECIMAL);
			DECLARE precio DECIMAL CAST(refLinea.precio AS DECIMAL);

			-- La cantidad tiene que ser un número entero mayor que 0 (2.5 cafés no vale)
			IF cantidad <= 0 OR cantidad <> FLOOR(cantidad) THEN
				THROW USER EXCEPTION MESSAGE 2951 VALUES('Cantidad no valida en la linea ' || CAST(posicion AS CHARACTER));
			END IF;

			-- El precio tampoco puede ser 0 ni negativo
			IF precio <= 0 THEN
				THROW USER EXCEPTION MESSAGE 2951 VALUES('Precio no valido en la linea ' || CAST(posicion AS CHARACTER));
			END IF;

			-- 6.3 Calculamos el subtotal y lo copiamos a la salida
			DECLARE subtotal DECIMAL cantidad * precio;
			SET OutputRoot.JSON.Data.lineas.Item[posicion].producto = refLinea.producto;
			SET OutputRoot.JSON.Data.lineas.Item[posicion].subtotal = subtotal;

			-- 6.4 Lo sumamos al total
			SET total = total + subtotal;

			-- 6.5 Pasamos a la siguiente línea
			SET posicion = posicion + 1;
			MOVE refLinea NEXTSIBLING REPEAT TYPE NAME;
		END WHILE;

		-- 7. Si el pedido es de 20 o más, descuento del 10 %
		IF total >= 20 THEN
			SET descuento = ROUND(total * 0.10, 2);
		END IF;

		-- 8. Datos finales
		SET OutputRoot.JSON.Data.mesa = InputRoot.JSON.Data.pedido.mesa;
		SET OutputRoot.JSON.Data.total = total;
		SET OutputRoot.JSON.Data.descuento = descuento;
		SET OutputRoot.JSON.Data.totalFinal = total - descuento;

		-- 9. Traza de fin
		CALL EscribirLog('INFO', 'Fin correcto. Lineas: ' || CAST(posicion - 1 AS CHARACTER));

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
		-- Escribe la traza en el rastreo de usuario (formato genérico, no es ningún estándar)
		LOG USER TRACE VALUES(nivel || ' - ' || texto);
	END;
END MODULE;
```

## Por qué así
- Los cálculos se hacen con `DECIMAL` para no arrastrar errores de redondeo con el dinero.
- Las comprobaciones generales (mesa y líneas) van **antes** del bucle, y las de cada línea, **dentro**, porque necesitan su posición.
- El descuento solo se calcula si hace falta; si no, se queda en 0 y `totalFinal` es igual a `total`.

## Para pensar
- ¿Qué pasa si `precio` viene como texto (`"1.50"`) en lugar de como número?
- ¿Y si hay 500 líneas? ¿Cambiarías algo del recorrido?
