# 006 · Joins y Uniones

Esta sección explora las dos grandes estrategias para combinar datos de múltiples tablas en PostgreSQL: los JOINs, que unen columnas horizontalmente según condiciones de relación, y los UNIONs, que apilan filas de varias consultas verticalmente. Se trabaja con INNER JOIN, LEFT JOIN, FULL OUTER JOIN y antijoins, junto con funciones agregadas y consultas complejas de tres y cuatro tablas.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Introducción a JOINs y UNIONs — Uniendo Resultados de Múltiples Tablas](001_INTRODUCCION_SECCION.md) | Diferencia conceptual entre JOIN (combinación horizontal) y UNION (apilamiento vertical), tipos de JOIN y el peligro del producto cartesiano. |
| 2 | [UNION y UNION ALL — Uniendo Resultados de Múltiples Consultas](002_UNION.md) | Cómo combinar resultados de varias consultas con UNION y UNION ALL, compatibilidad de tipos y uso de ORDER BY en el resultado final. |
| 3 | [JOINs Implícitos (WHERE) vs JOINs Explícitos — Riesgos y Buenas Prácticas](003_UNION_WHERE.md) | Comparación entre JOIN implícito con WHERE y JOIN explícito, riesgos del producto cartesiano y uso de alias para resolver ambigüedades. |
| 4 | [INNER JOIN vs WHERE JOIN — Comparativa y Tipos de JOINs](004_INNER_JOIN.md) | Sintaxis del INNER JOIN explícito, diagramas de Venn de los distintos tipos de JOIN y buenas prácticas para consultas con múltiples tablas. |
| 5 | [Gestión de Secuencias — ALTER SEQUENCE y Manejo de IDs Duplicados](005_INSERTAR_SECUENCIAS.md) | Qué son las secuencias SERIAL, cómo detectar y resolver conflictos de IDs duplicados con ALTER SEQUENCE, y buenas prácticas de uso. |
| 6 | [FULL OUTER JOIN — Encontrando Registros No Relacionados en Ambas Tablas](006_FULL_OUTER_JOIN.md) | Uso del FULL OUTER JOIN para identificar registros sin correspondencia en ninguna de las dos tablas, con casos de uso en auditoría y migraciones. |
| 7 | [LEFT EXCLUSIVE JOIN (Antijoin) — Encontrando Registros sin Relación](007_RIGHT_OUTER_JOIN_EXCLUSIVE.md) | Patrón de LEFT EXCLUSIVE JOIN usando WHERE columna IS NULL para detectar registros de una tabla sin contraparte en otra (antijoin). |
| 8 | [Funciones Agregadas con JOINs y Unión de Resultados (UNION)](008_AGGREGATIONS_JOINS.md) | Aplicación de COUNT y GROUP BY sobre JOINs, manejo de nulos en resultados agregados y combinación de consultas con UNION. |
| 9 | [Consultas Complejas con Múltiples JOINs y Subqueries — Idiomas Oficiales por Continente](009_MULTIPLES_JOINS_AGRUPACIONES.md) | Construcción incremental de consultas con tres tablas, filtros con WHERE, subqueries y detección de problemas de normalización. |
| 10 | [Consultas con 4 Tablas — Normalización de Idiomas y Buenas Prácticas con Alias](010_CUARTA_RELACION_QUERY.md) | Implementación de consultas con cuatro tablas relacionadas, reemplazo de texto directo por claves normalizadas y uso de alias descriptivos. |

---

## Navegación

[⬅️ Anterior: Separación de Datos en Otras Tablas](../005_SEPARACION_DATA_OTRAS_TABLAS/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Fechas e Intervalos ➡️](../007_FECHAS_INTERVALOS/README.md)
