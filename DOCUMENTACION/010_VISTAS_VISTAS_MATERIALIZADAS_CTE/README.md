# 010 · Vistas, Vistas Materializadas y CTE

Esta sección cubre tres herramientas clave para organizar y reutilizar consultas en PostgreSQL: las vistas (alias de queries), las vistas materializadas (resultados persistidos en disco) y las Common Table Expressions (CTE), incluyendo su forma recursiva para recorrer estructuras jerárquicas.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Sección 13: Vistas, Vistas Materializadas y Common Table Expressions (CTE)](001_INTRODUCCION_SECCION.md) | Introducción a los objetivos de la sección: vistas, vistas materializadas y CTE recursivos. |
| 2 | [Vistas (Views) en PostgreSQL — Creación, Uso y Gestión con DATE_TRUNC](002_VIEWS.md) | Cómo crear vistas con `CREATE VIEW` y simplificar queries complejos usando `DATE_TRUNC` para agrupar por fecha. |
| 3 | [Vistas Materializadas (Materialized Views) — Rendimiento y Datos Persistidos](003_MATERIALIZED_VIEWS.md) | Diferencias entre vistas normales y materializadas, y cómo refrescarlas con `REFRESH MATERIALIZED VIEW`. |
| 4 | [Gestión de Vistas — Renombrado (ALTER VIEW / ALTER MATERIALIZED VIEW)](004_RENOMBRANDO_VISTAS.md) | Cómo renombrar vistas normales y materializadas con `ALTER VIEW` y las consideraciones por versión de PostgreSQL. |
| 5 | [Common Table Expressions (CTE) — WITH para Simplificar Queries Complejos](005_CTE.md) | Qué son los CTE, cómo usarlos como tablas virtuales temporales y en qué se diferencian de subqueries y vistas. |
| 6 | [Common Table Expressions (CTE) Múltiples — Composición de Tablas Virtuales](006_MULTIPLE_CTE.md) | Cómo definir varios CTE independientes en una misma consulta y combinarlos como bloques de construcción. |
| 7 | [CTE Recursivos (WITH RECURSIVE) — Introducción y Conceptos Fundamentales](007_RECURSIVE_CTE.md) | Sintaxis de `WITH RECURSIVE`, diferencia entre parte inicial (anchor) y parte recursiva, y condición de parada. |
| 8 | [CTE Recursivo con Estructura Jerárquica — Organigrama de Empleados](008_JERARQUIQUE_RECURSIVE_CTE.md) | Creación de una tabla con jerarquía de empleados para preparar la implementación de consultas recursivas. |
| 9 | [CTE Recursivo para Jerarquías — Obteniendo la Cadena de Mando](009_JERARQUIQUE_RECURSIVE_CTE_2.md) | Implementación del CTE recursivo para obtener todos los subordinados directos e indirectos de un empleado. |
| 10 | [CTE Recursivo con Control de Profundidad — Limitando Niveles Jerárquicos](010_RESURSIVE_CTE_WITH_DEPTH_CONTROL.md) | Cómo añadir una columna de nivel y limitar la recursión a N niveles para mejorar el rendimiento. |

---

## Navegación

[⬅️ Anterior: Diseño de Bases de Datos](../009_DISENO_BASE_DATOS/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Funciones Personalizadas ➡️](../011_FUNCIONES_PERSONALIZADAS/README.md)
