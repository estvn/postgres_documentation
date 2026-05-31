# 013 · Triggers

Los triggers (disparadores) son objetos de base de datos que ejecutan código automáticamente en respuesta a eventos sobre una tabla (INSERT, UPDATE, DELETE). Esta sección cubre desde los fundamentos conceptuales hasta técnicas avanzadas como encriptación de contraseñas, autenticación segura y disparo selectivo con condiciones.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Introducción a Triggers](001_INTRODUCCION_TRIGGERS.md) | Explica qué son los triggers, sus eventos de activación (INSERT, UPDATE, DELETE), los momentos de ejecución (BEFORE/AFTER) y las variables especiales OLD y NEW. |
| 2 | [Encriptación de Contraseñas con pgcrypto](002_ENCRIPTACION_CONTRASENAS.md) | Muestra cómo instalar la extensión pgcrypto y encriptar contraseñas con bcrypt para evitar el almacenamiento en texto plano. |
| 3 | [Procedimiento de Autenticación](003_PROCEDIMIENTO_AUTENTICACION.md) | Crea un procedimiento almacenado de login que valida credenciales con pgcrypto, actualiza last_login y registra intentos fallidos en auditoría. |
| 4 | [Triggers: Creación y Ejecución de Funciones](004_TRIGGERS_EXEC_FUNCTION.md) | Detalla la sintaxis de CREATE TRIGGER, la diferencia entre BEFORE y AFTER, y cómo asociar una función que retorna TRIGGER a una tabla para auditoría de login. |
| 5 | [Triggers con Condición WHEN](005_TRIGGER_WHEN.md) | Enseña a usar la cláusula WHEN con IS DISTINCT FROM para que el trigger se dispare únicamente cuando cambia una columna específica, evitando ejecuciones innecesarias. |

---

## Navegación

[⬅️ Anterior: Procedimientos Almacenados](../012_PROCEDIMIENTOS_ALMACENADOS/README.md) · [⬆️ Índice general](../../README.md)
