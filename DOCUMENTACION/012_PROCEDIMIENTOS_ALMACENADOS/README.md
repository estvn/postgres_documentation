# 012 · Procedimientos Almacenados

Esta sección cubre los procedimientos almacenados en PostgreSQL: qué son, en qué se diferencian de las funciones y cómo implementarlos para centralizar lógica de negocio delicada, controlar transacciones y registrar historial de operaciones con `COMMIT` y `ROLLBACK`.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Procedimientos Almacenados (Stored Procedures) — Introducción y Fundamentos](001_PROCEDIMIENTOS_ALMACENADOS.md) | Introduce el concepto de procedimiento almacenado, lo diferencia de las funciones y presenta sus casos de uso más comunes. |
| 2 | [Funciones que Retornan Tablas (RETURNS TABLE) — Introducción](002_FUNCION_RETURNS_TABLE.md) | Explica cómo crear funciones que devuelven una tabla completa usando `RETURNS TABLE` y `RETURN QUERY` para encapsular consultas. |
| 3 | [Procedimientos Almacenados — Inserción Controlada y Manejo de Transacciones](003_STORES_PROCEDURES.md) | Muestra cómo crear procedimientos con `CREATE OR REPLACE PROCEDURE`, invocarlos con `CALL` y manejar `COMMIT`/`ROLLBACK` dentro de ellos. |
| 4 | [Procedimientos Almacenados — Actualización de Salarios y Registro Histórico](004_STORED_PROCEDURES_2.md) | Implementa un procedimiento que combina `UPDATE` e `INSERT` para actualizar salarios y registrar cada cambio en una tabla de auditoría. |
| 5 | [Procedimiento Almacenado Completo — Aumento Salarial con Historial](005_COMPLETE_STORED_PROCEDURE.md) | Construye el procedimiento completo de aumento salarial con cálculo dinámico de porcentajes, uso de funciones auxiliares y manejo de múltiples operaciones en una transacción. |

---

## Navegación

[⬅️ Anterior: Funciones Personalizadas](../011_FUNCIONES_PERSONALIZADAS/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Triggers ➡️](../013_TRIGGERS/README.md)
