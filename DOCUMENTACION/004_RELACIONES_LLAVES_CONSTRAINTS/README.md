# 004 · Relaciones, Llaves y Constraints

Esta sección cubre los pilares de la integridad de datos en PostgreSQL: cómo relacionar tablas mediante llaves primarias y foráneas, cómo proteger los datos con restricciones CHECK, y cómo acelerar las consultas con índices. Al finalizar, comprenderás por qué una base de datos bien diseñada es la última línea de defensa contra datos inválidos.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Constraints (Restricciones) y Diseño de Base de Datos](001_INTRODUCCION_SECCION.md) | Introduce la filosofía "basura entra, basura sale" y presenta todos los tipos de constraints disponibles en PostgreSQL. |
| 2 | [Introducción a las Relaciones en Bases de Datos (Uno a Uno, Uno a Muchos, Muchos a Muchos)](002_INTRODUCCION_RELACIONES.md) | Explica los tipos de relaciones entre tablas (1:1, 1:N, N:M) y por qué las bases de datos reales siempre tienen múltiples tablas. |
| 3 | [Llaves en Bases de Datos — Primary, Foreign, Composite, Candidate y Super Key](003_INTRODUCCION_LLAVES.md) | Describe cada tipo de llave, su propósito en la integridad referencial y las reglas de compatibilidad de tipos de dato. |
| 4 | [Creación de Llaves Primarias (PRIMARY KEY) y Limpieza de Datos Duplicados](004_AÑADIR_LLAVE_PRIMARIA.md) | Muestra cómo inspeccionar una tabla, eliminar duplicados y definir una PRIMARY KEY con `ALTER TABLE`. |
| 5 | [Restricciones CHECK — Validando Datos en la Base de Datos](005_CONSTRAINT_CHECK.md) | Enseña a crear restricciones CHECK para rechazar valores inválidos como áreas o poblaciones negativas. |
| 6 | [Restricción CHECK con Múltiples Opciones (IN) — Validación de Continentes](006_CHECK_MULTIPLES_POSIBILIDADES.md) | Amplía el uso de CHECK combinando condiciones OR y el operador IN para validar campos categóricos. |
| 7 | [Gestión de Constraints CHECK — Eliminación (DROP) y Recuperación de Estructura](007_DROP_CONSTRAINT.md) | Explica cómo eliminar un constraint existente con DROP y recrearlo con nuevos valores permitidos. |
| 8 | [Introducción a Índices en Bases de Datos](008_INDICES_BASE_DATOS.md) | Presenta el concepto de índice, cómo aceleran las búsquedas y cuándo no pueden utilizarse. |
| 9 | [Creación de Índices en PostgreSQL — Únicos y No Únicos](009_CREANDO_INDICES.md) | Demuestra cómo identificar columnas candidatas y crear índices únicos y no únicos con `CREATE INDEX`. |
| 10 | [Índices Compuestos Únicos y Resolución de Duplicados](010_UNIQUE_INDEX.md) | Aborda la creación de índices únicos compuestos sobre múltiples columnas y la resolución previa de duplicados. |
| 11 | [Creación de Foreign Keys (Llaves Foráneas) — Relaciones entre Tablas](011_CREANDO_LLAVES_FORANEAS.md) | Explica cómo definir Foreign Keys con `ALTER TABLE ... ADD CONSTRAINT ... REFERENCES` y las opciones de ON DELETE. |
| 12 | [Foreign Keys en countrylanguage y Gestión de Integridad Referencial](012_LLAVES_FORANEAS.md) | Aplica la creación de Foreign Keys con SQL y herramientas visuales, y verifica que la FK previene eliminaciones inválidas. |
| 13 | [ON DELETE CASCADE — Eliminación en Cascada y Buenas Prácticas con Llaves Primarias](013_ON_DELETE_CASCADE.md) | Muestra cómo CASCADE propaga automáticamente las eliminaciones a registros hijos y cierra la sección con reflexiones sobre llaves primarias. |

---

## Navegación

[⬅️ Anterior: Funciones Agregadas, Agrupamiento y Ordenamiento](../003_FUNCIONES_AGREGADAS_AGRUPAMIENTO_ORDENAMIENTO/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Separación de Datos en Otras Tablas ➡️](../005_SEPARACION_DATA_OTRAS_TABLAS/README.md)
