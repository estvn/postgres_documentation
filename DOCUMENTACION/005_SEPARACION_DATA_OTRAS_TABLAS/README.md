# 005 · Separación de Datos en Otras Tablas

Esta sección aborda el proceso de normalización de tablas existentes: cómo identificar columnas con datos repetidos, crear tablas auxiliares, migrar la información masivamente y actualizar las relaciones sin perder integridad. Es el flujo completo de refactorización de una base de datos en producción.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Migración de Datos y Normalización — Creando Nuevas Tablas desde Datos Existentes](001_INTRODUCCION_SECCION.md) | Introduce el problema de datos repetidos en tablas ya pobladas y presenta el flujo general para normalizar usando `INSERT INTO ... SELECT`. |
| 2 | [Migración de Continentes — Creación de Tabla Normalizada y Volcado Masivo de Datos](002_TABLA_CONTINENTES.md) | Crea la tabla `continent`, decide su estructura y migra los valores únicos con `INSERT INTO ... SELECT DISTINCT`. |
| 3 | [Preparación para Migración — Backup, Drop de CHECK y Copia de Seguridad](003_RELACION_CHECKS_RESPALDO_COUNTRY.md) | Explica cómo crear una tabla de respaldo, eliminar constraints que bloquean la migración y armar un plan de reversión antes de operar en producción. |
| 4 | [Migración Masiva de Datos — Actualización de Continentes con Subquery](004_ACTUALIZACION_MASIVA.md) | Muestra cómo verificar con `SELECT` antes de ejecutar un `UPDATE` masivo que reemplaza texto por el código numérico del continente usando subqueries. |

---

## Navegación

[⬅️ Anterior: Relaciones, Llaves y Constraints](../004_RELACIONES_LLAVES_CONSTRAINTS/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Joins y Uniones ➡️](../006_JOINS_UNIONES/README.md)
