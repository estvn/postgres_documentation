# 008 · Generación de Claves Primarias

Esta sección cubre las distintas estrategias disponibles en PostgreSQL para generar claves primarias de forma automática. Se comparan `SERIAL`, `IDENTITY`, `UUID` y secuencias, analizando las ventajas y casos de uso de cada enfoque para diseñar tablas robustas y escalables.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Generación Automática de Llaves Primarias — SERIAL, IDENTITY, UUID y Secuencias](001_INTRODUCCION_SECCION.md) | Presenta el problema de gestionar IDs manualmente y resume las cuatro estrategias de generación automática disponibles en PostgreSQL. |
| 2 | [SERIAL vs IDENTITY — Comparativa y Ventajas del Identity](002_SERIAL_VS_IDENTITY.md) | Compara `SERIAL` e `IDENTITY` en comportamiento, secuencias asociadas, huecos por inserciones fallidas y opciones de configuración como `ALWAYS`. |
| 3 | [Llaves Primarias Compuestas — Combinaciones Únicas de Múltiples Columnas](003_CLAVE_PRIMARIA_COMPUESTA.md) | Explica cómo definir una clave primaria usando dos o más columnas para garantizar unicidad combinada, con casos de uso como likes y tablas intermedias. |
| 4 | [UUID — Identificadores Únicos Universales como Llaves Primarias](004_UUIDS.md) | Enseña a usar `gen_random_uuid()` y la extensión `uuid-ossp` para crear claves primarias UUID con sus ventajas en sistemas distribuidos y APIs. |
| 5 | [Secuencias (SEQUENCES) — Creación, Uso y Gestión de Valores Automáticos](005_SECUENCIAS.md) | Muestra cómo crear y gestionar secuencias independientes con `nextval()`, `currval()` y opciones de configuración para compartirlas entre múltiples tablas. |

---

## Navegación

[⬅️ Anterior: Fechas e Intervalos](../007_FECHAS_INTERVALOS/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Diseño de Bases de Datos ➡️](../009_DISENO_BASE_DATOS/README.md)
