# 002 · Generalidades de SQL

Esta sección cubre los fundamentos esenciales de SQL: desde la diferencia entre bases de datos relacionales y no relacionales hasta las operaciones CRUD completas. Se trabaja con comandos DDL y DML en PostgreSQL, incorporando buenas prácticas de escritura de consultas y el uso de funciones de manipulación de texto.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Inicio de la Sección 3 — Fundamentos de Consultas SQL](001_INTRODUCCION_SECCION.md) | Presenta los objetivos de la sección, las operaciones CRUD y la metodología de aprendizaje basada en tareas prácticas. |
| 2 | [Fundamentos de Bases de Datos — SQL vs NoSQL](002_INTRODUCCION_BASES_DATOS.md) | Explica qué es una base de datos, diferencia entre motores relacionales y no relacionales, y cuándo usar cada enfoque. |
| 3 | [Creación de Tablas con SQL — Comandos DDL](003_PRIMERA_TABLA.md) | Enseña a crear tablas con `CREATE TABLE`, aplicar restricciones como `UNIQUE` y comprender el ciclo COMMIT/ROLLBACK. |
| 4 | [Inserción de Datos (INSERT) — Tarea Práctica y Solución](004_INSERTAR_REGISTROS.md) | Cubre la sintaxis de `INSERT INTO`, inserción de múltiples registros y el manejo de violaciones de restricciones. |
| 5 | [Actualización de Datos (UPDATE) y la Importancia del WHERE](005_ACTUALIZAR_REGISTROS.md) | Explica el comando `UPDATE`, el riesgo de omitir `WHERE`, el concepto de auto-commit y buenas prácticas para actualizaciones seguras. |
| 6 | [Consultas de Selección (SELECT), Límites y Estructura de Tablas](006_SELECCIONAR_REGISTROS.md) | Domina la sintaxis de `SELECT`, el uso de `LIMIT` y `OFFSET` para paginación, y cómo modificar la estructura de una tabla con `ALTER TABLE`. |
| 7 | [La Cláusula WHERE y Búsquedas con LIKE](007_CLAUSULA_WHERE.md) | Muestra el uso de `WHERE` en SELECT, UPDATE y DELETE, junto con el operador `LIKE` y sus comodines para búsquedas de texto. |
| 8 | [Eliminación de Datos (DELETE) y Destrucción de Tablas (DROP/TRUNCATE)](008_DELETE_DROP_TRUNCATE.md) | Explica `DELETE FROM`, la diferencia entre `DROP TABLE` y `TRUNCATE`, y los riesgos de operar sin cláusula `WHERE`. |
| 9 | [Funciones de Strings en SELECT (LOWER, UPPER, LENGTH, CONCAT, TRIM)](009_FUNCIONES_STRING.md) | Introduce funciones de texto como `LOWER()`, `UPPER()`, `CONCAT()` y `TRIM()`, y el uso de alias para renombrar columnas en resultados. |
| 10 | [Separación de Nombres con SUBSTRING y POSITION](010_SUBSTRING_POSITION.md) | Enseña a extraer partes de un texto con `SUBSTRING()` y `POSITION()`, combinándolos para separar nombres y apellidos de un campo. |

---

## Navegación

[⬅️ Anterior: Configuración del Entorno](../001_CONFIGURACION_ENTORNO/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Funciones Agregadas, Agrupamiento y Ordenamiento ➡️](../003_FUNCIONES_AGREGADAS_AGRUPAMIENTO_ORDENAMIENTO/README.md)
