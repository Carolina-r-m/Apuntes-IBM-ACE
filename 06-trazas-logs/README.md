# 06 · Trazas (logs)

## La idea
Una traza deja escrito **qué está haciendo el flujo**: cuándo empieza, qué datos recibe y si algo falla. Sirve para depurar y para saber qué pasó después.

> Cada empresa o equipo define su propio **estándar de log**. Esto es solo una idea **genérica**; no es ningún estándar oficial ni interno.

## Qué conviene registrar
1. **Inicio** del flujo (nombre del flujo).
2. **Datos clave** que entran (sin datos personales ni sensibles).
3. **Fin** correcto.
4. **Error**, con un mensaje claro.

## Herramientas de la documentación
- Nodo Trace: [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=nodes-trace-node)
- Sentencia LOG de ESQL: [documentación](https://www.ibm.com/docs/es/integration-bus/10.0.0?topic=statements-log-statement)

## Ejemplo genérico: preparar el texto del log
```sql
CREATE PROCEDURE EscribirLog(IN nivel CHARACTER, IN texto CHARACTER) BEGIN
	-- 1. Construimos el texto con el nivel y el mensaje
	SET Environment.Log.Texto = nivel || ' - ' || texto;
END;
```
Y se llama así dentro del `Main`:
```sql
-- 1. Traza de inicio
CALL EscribirLog('INFO', 'Inicio del flujo Libros');
```
Después, un nodo **Trace** puede escribir `${Environment.Log.Texto}`.

## Buenas prácticas
- Mismo formato en todos los flujos.
- No registrar contraseñas ni datos personales.
- Mensajes cortos y claros.
