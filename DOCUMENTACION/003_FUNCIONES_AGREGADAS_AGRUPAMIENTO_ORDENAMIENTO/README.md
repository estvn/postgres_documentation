# 003 · Funciones Agregadas, Agrupamiento y Ordenamiento

Esta sección enseña a generar reportes y resumir datos en PostgreSQL con funciones agregadas (COUNT, SUM, AVG, MIN, MAX, ROUND), filtrado por rangos con BETWEEN, agrupamiento con GROUP BY y su filtrado con HAVING, y eliminación de duplicados con DISTINCT. Todo se practica sobre un dataset realista de 1,032 usuarios, cerrando con un caso avanzado de extracción de dominios de email y una introducción a las subqueries.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Introducción: Funciones Agregadas y Reportes](001_INTRODUCCION_SECCION.md) | Presenta el propósito de las funciones agregadas, su portabilidad entre motores SQL y el rol de los reportes en el trabajo diario con datos. |
| 2 | [Preparación del Dataset (tabla users)](002_PREPARACION_DATASET.md) | Carga y describe la tabla users de 1,032 registros (UUID, nombres, email, IP, followers, following) como base común para los ejercicios. |
| 3 | [Filtros con WHERE, Comparaciones y BETWEEN](003_BETWEEN.md) | Filtra con WHERE y AND, ordena con ORDER BY (ASC/DESC) y usa BETWEEN para rangos inclusivos frente a los operadores >= y <=. |
| 4 | [Funciones Agregadas: COUNT, MIN, MAX, AVG, SUM y ROUND](004_FUNCIONES_AGREGADAS.md) | Calcula totales, extremos, promedios y sumas sobre columnas, redondea con ROUND y aclara que las agregadas resumen sin devolver filas individuales. |
| 5 | [GROUP BY: agrupar para estadísticas por categoría](005_GROUP_BY.md) | Diferencia AND de OR, agrupa filas con GROUP BY, explica el error de columnas fuera del GROUP BY y el orden lógico de ejecución del query. |
| 6 | [Terminología SQL: DDL, DML, TCL, DQL](006_TERMINOLOGIA.md) | Clasifica los comandos SQL por categoría y refuerza la estructura completa y el orden de escritura vs ejecución de una consulta SELECT. |
| 7 | [Cláusula HAVING: filtrar grupos](007_HAVING.md) | Explica por qué WHERE no filtra agregaciones y cómo HAVING filtra grupos después de GROUP BY, con la comparativa WHERE vs HAVING. |
| 8 | [DISTINCT: eliminar duplicados](008_DISTINCT.md) | Obtiene valores únicos con DISTINCT, lo compara con GROUP BY, advierte sobre datos sucios y recomienda normalizar con tablas de referencia. |
| 9 | [GROUP BY avanzado: dominios de email](009_GROUP_BY_AVANZADO.md) | Extrae dominios con POSITION y SUBSTRING, los cuenta con GROUP BY y HAVING, alerta sobre el falso positivo de agrupar por columna única y crea una función reutilizable. |
| 10 | [Introducción a Subqueries](010_SUBQUERIES.md) | Define las subconsultas y dónde colocarlas (SELECT, FROM, WHERE, HAVING), exige alias en FROM y advierte sobre su costo de rendimiento en tablas grandes. |

---

## Navegación

[⬅️ Anterior: 002_GENERALIDADES](../002_GENERALIDADES/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: 004_RELACIONES_LLAVES_CONSTRAINTS ➡️](../004_RELACIONES_LLAVES_CONSTRAINTS/README.md)
