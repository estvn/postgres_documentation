# 007 · Fechas e Intervalos

Esta sección cubre el manejo completo de fechas en PostgreSQL: desde funciones básicas para obtener la fecha y hora actuales hasta operaciones con intervalos, cálculo de diferencias entre fechas y clasificación condicional con `CASE`. Se hace especial énfasis en construir consultas dinámicas que no dependan de valores "duros" en el código.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Manejo de Fechas en PostgreSQL — Extracción, Intervalos y Funciones Dinámicas](001_INTRODUCCION_SECCION.md) | Introduce la importancia del manejo de fechas, la diferencia entre datos estáticos y dinámicos, y las funciones clave de la sección. |
| 2 | [Funciones de Fecha en PostgreSQL — NOW, CURRENT_DATE, CURRENT_TIME y DATE_PART](002_FUNCIONES_BASICAS_FECHAS.md) | Explica cómo obtener la fecha y hora actuales con `NOW()`, `CURRENT_DATE` y `CURRENT_TIME`, y cómo extraer componentes con `DATE_PART()`. |
| 3 | [Consultas con Rangos de Fechas — Comparaciones, BETWEEN y Agregaciones](003_CONSULTAS_FECHAS.md) | Muestra cómo comparar fechas con operadores relacionales, usar `BETWEEN` para rangos inclusivos y aplicar `MIN`/`MAX` sobre columnas de fecha. |
| 4 | [Operaciones con Fechas — Suma de Días, Meses, Años e INTERVAL](004_INTERVALOS.md) | Enseña a sumar días, meses y años a una fecha usando el operador `+` e `INTERVAL`, incluyendo la generación dinámica de intervalos con `MAKE_INTERVAL()`. |
| 5 | [Diferencia entre Fechas — AGE, INTERVAL y Actualizaciones Dinámicas](005_DIFERENCIA_FECHAS_ACTUALIZACIONES.md) | Explica cómo calcular la antigüedad con `AGE()`, extraer componentes del resultado y realizar actualizaciones masivas de fechas con `INTERVAL`. |
| 6 | [CASE — Clasificación Condicional para Rangos de Antigüedad](006_CLAUSULA_CASE_THEN.md) | Detalla el uso de `CASE WHEN ... THEN ... END` para clasificar registros en rangos personalizados basados en fechas e intervalos calculados. |

---

## Navegación

[⬅️ Anterior: Joins y Uniones](../006_JOINS_UNIONES/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Generación de Claves Primarias ➡️](../008_GENERACION_CLAVES_PRIMARIAS/README.md)
