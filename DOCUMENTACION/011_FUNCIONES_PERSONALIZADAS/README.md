# 011 · Funciones Personalizadas

Esta sección introduce la creación de funciones personalizadas en PostgreSQL usando PL/pgSQL. Se cubren los fundamentos del lenguaje procedimental, la declaración de variables, el uso de queries internos, estructuras condicionales y el tipo especial ROWTYPE para manejar filas completas como variables.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Funciones en PostgreSQL (PL/pgSQL) — Introducción y Fundamentos](001_FUNCIONES_POSTGRES.md) | Introduce qué son las funciones en PostgreSQL, cuándo usarlas y la sintaxis básica de PL/pgSQL. |
| 2 | [Creación de Funciones en PostgreSQL (PL/pgSQL) — Primera Función Práctica](002_FUNCION_POSTGRES.md) | Enseña a crear funciones con `CREATE OR REPLACE FUNCTION`, definir argumentos, tipos de retorno y llamarlas desde `SELECT`. |
| 3 | [Funciones con Múltiples Variables y Queries Internos — Cálculo de Aumento Salarial](003_FUNCIONES_MULTIPLES_QUERIES.md) | Muestra cómo declarar múltiples variables, ejecutar queries internos y almacenar resultados con `INTO` dentro de una función. |
| 4 | [Condicionales (IF) y Manejo de Excepciones (RAISE EXCEPTION) en Funciones PL/pgSQL](004_IF_ELSE.md) | Explica cómo usar estructuras `IF-THEN-ELSE` y lanzar excepciones con `RAISE EXCEPTION` para controlar flujos inválidos. |
| 5 | [ROWTYPE — Manejo de Filas Completas en Funciones PL/pgSQL](005_ROWTYPE.md) | Presenta `ROWTYPE` para almacenar una fila entera de una tabla en una sola variable y acceder a sus columnas con notación de punto. |

---

## Navegación

[⬅️ Anterior: Vistas, Vistas Materializadas y CTE](../010_VISTAS_VISTAS_MATERIALIZADAS_CTE/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Procedimientos Almacenados ➡️](../012_PROCEDIMIENTOS_ALMACENADOS/README.md)
