# Consultas de Selección (SELECT), Límites y Estructura de Tablas

**Objetivos:**

- Dominar la sintaxis básica de `SELECT` para consultar datos
- Comprender el uso del asterisco (`*`) como comodín de columnas
- Implementar `LIMIT` y `OFFSET` para paginación de resultados
- Aprender a modificar la estructura de una tabla (`ALTER TABLE`)
- Entender las implicaciones de cambiar tipos de datos en tablas con datos existentes
- Reconocer la importancia de conocer la estructura de la tabla antes de consultar

---

## La Importancia del SELECT

> *"Usualmente, donde la mayor parte del tiempo vamos a pasar es escribiendo sentencias de selección."*

| Operación | Frecuencia relativa | Por qué |
|-----------|--------------------|---------|
| `SELECT` | 80-90% | Analizar datos, generar reportes, validar información |
| `INSERT` | 5-10% | Agregar nuevos registros |
| `UPDATE` | 5% | Corregir o actualizar datos existentes |
| `DELETE` | <1% | Eliminar datos (muchas veces es lógico, no físico) |
| `CREATE/ALTER` | Ocasional | Cambios en estructura (más común al inicio) |

### Relación entre SELECT y otras operaciones

| Operación | Dependencia de SELECT |
|-----------|----------------------|
| `UPDATE` | Alta — la cláusula `WHERE` usa la misma lógica que `SELECT` |
| `DELETE` | Alta — mismo patrón: verificar con `SELECT` antes de eliminar |
| `INSERT` | Baja — aunque se puede usar `SELECT` para insertar desde otra tabla |

> **Tip del instructor:** "Cuando ustedes seleccionan los registros y ya tienen bien la cláusula WHERE, entonces pueden proceder a hacer una actualización. Es una forma más segura."

---

## Sintaxis Básica de SELECT

### Comando fundamental

```sql
SELECT * FROM users;
```

### ¿Qué significa cada parte?

| Componente | Significado |
|------------|-------------|
| `SELECT` | Palabra reservada para consultar |
| `*` (asterisco) | "Todas las columnas" de la tabla |
| `FROM` | Indica de qué tabla provienen los datos |
| `users` | Nombre de la tabla |
| `;` | Fin de la sentencia (opcional con una sola) |

### Flexibilidad de formato

```sql
-- Todo en una línea (válido)
SELECT * FROM users;

-- Múltiples líneas (más legible)
SELECT *
FROM users;

-- Con beautify (estándar recomendado)
SELECT *
FROM users;
```

> **Nota:** SQL es flexible con saltos de línea y espacios. El beautify (`⌘⇧F`) estandariza el formato.

---

## Limitando Resultados: LIMIT

### Problema

Una tabla puede tener millones de registros. No queremos cargarlos todos.

### Solución

```sql
SELECT * FROM users LIMIT 2;
```

### ¿Qué hace?

| Sin LIMIT | Con LIMIT 2 |
|-----------|-------------|
| Devuelve **todos** los registros | Devuelve **solo los primeros 2** |

### Ejemplos prácticos

```sql
-- Primeros 5 registros
SELECT * FROM users LIMIT 5;

-- Primer registro
SELECT * FROM users LIMIT 1;

-- Primeros 100 (comportamiento por defecto en muchos clientes visuales)
SELECT * FROM users LIMIT 100;
```

> **Tip PostgreSQL (DBA Senior):** En PostgreSQL, sin `ORDER BY`, el `LIMIT` no garantiza qué registros obtienes. La base de datos puede devolver filas en cualquier orden. Para paginación predecible, siempre usen `ORDER BY` con `LIMIT`.

---

## Paginación con OFFSET

### Escenario

Queremos mostrar resultados página por página (ej. 5 resultados por página).

| Página | Registros | LIMIT | OFFSET |
|--------|-----------|-------|--------|
| 1 | Registros 1-5 | 5 | 0 (por defecto) |
| 2 | Registros 6-10 | 5 | 5 |
| 3 | Registros 11-15 | 5 | 10 |

### Sintaxis

```sql
-- Saltarse los primeros 2 registros, mostrar los siguientes 2
SELECT * FROM users LIMIT 2 OFFSET 2;
```

### Desglose del ejemplo

| Registro | ¿Se muestra? | Explicación |
|----------|--------------|-------------|
| Registro 1 | ❌ | Saltado por OFFSET 2 |
| Registro 2 | ❌ | Saltado por OFFSET 2 |
| Registro 3 | ✅ | Primer registro después del OFFSET |
| Registro 4 | ✅ | Segundo registro (LIMIT 2) |
| Registro 5+ | ❌ | No entran por LIMIT 2 |

### Fórmula para paginación

```sql
-- Página N, con X resultados por página
SELECT * FROM users 
LIMIT {resultados_por_pagina} 
OFFSET {(pagina - 1) * resultados_por_pagina};
```

**Ejemplo:** Página 3, 10 resultados por página
```sql
SELECT * FROM users LIMIT 10 OFFSET 20;  -- (3-1)*10 = 20
```

---

## Comportamiento por Defecto de los Clientes Visuales

| Herramienta | Límite por defecto | Por qué |
|-------------|-------------------|---------|
| Table Plus | ~100-1000 filas | No cargar millones de filas innecesariamente |
| pgAdmin | ~100-500 filas | Mismo principio |
| DBeaver | ~200 filas | Rendimiento |

> **Explicación:** "Si ustedes tienen un millón de registros en su tabla, no va a querer cargar un millón de registros solo para ver un par de columnas."

---

## Modificación de Estructura de Tabla (ALTER TABLE)

### Expansión de columna (segura)

```sql
-- Cambiar VARCHAR(10) a VARCHAR(100) - SEGURO
ALTER TABLE users ALTER COLUMN name TYPE VARCHAR(100);
```

| ¿Funciona? | Por qué |
|------------|---------|
| ✅ Sí | Todos los datos existentes (máx 10 chars) caben en 100 |
| No hay pérdida | Expansión no elimina datos |

### Reducción de columna (peligrosa)

```sql
-- Cambiar VARCHAR(100) a VARCHAR(5) - PELIGROSO
ALTER TABLE users ALTER COLUMN name TYPE VARCHAR(5);
```

| ¿Funciona? | Por qué |
|------------|---------|
| ❌ Error | Existen nombres como "Fernando" (8 chars) que no caben en 5 |

**Mensaje de error típico:**
```
ERROR: value too long for type character varying(5)
DETAIL: Column "name" contains values that exceed the new length limit.
```

### Solución para reducir una columna

```sql
-- 1. Verificar qué registros exceden el límite
SELECT * FROM users WHERE LENGTH(name) > 5;

-- 2. Actualizar o truncar los nombres largos
UPDATE users SET name = LEFT(name, 5) WHERE LENGTH(name) > 5;

-- 3. Ahora sí, modificar la columna
ALTER TABLE users ALTER COLUMN name TYPE VARCHAR(5);
```

> **Tip PostgreSQL (DBA Senior):** Cambiar la estructura de una tabla con datos existentes es una operación delicada. En producción, se hace con:
> - Ventanas de mantenimiento
> - Backups previos
> - Transacciones (para poder hacer ROLLBACK)
> - Migraciones por fases

---

## Conociendo la Estructura de una Tabla

### ¿Por qué es importante?

> *"Ustedes tienen que tener un conocimiento sobre cómo es la estructura de su tabla, qué restricciones hay, qué pueden grabar, cuáles son los límites de los registros."*

### Métodos para ver estructura

| Método | Comando/Acción | Información que muestra |
|--------|----------------|------------------------|
| **Table Plus** | Vista "Structure" | Tipo de dato, constraints, defaults |
| **pgAdmin** | Ver tabla → Properties | Columnas, llaves, índices |
| **SQL (PostgreSQL)** | `\d users` (en psql) | Estructura completa |
| **SQL estándar** | `SELECT * FROM information_schema.columns` | Metadata detallada |

### Qué revisar antes de modificar

| Elemento | Pregunta clave |
|----------|----------------|
| **Tipo de dato** | ¿Caben mis datos aquí? |
| **Longitud** | ¿VARCHAR(10) es suficiente? |
| **Restricciones** | ¿Hay UNIQUE, NOT NULL, CHECK? |
| **Llaves foráneas** | ¿Otras tablas dependen de esta columna? |

---

## Resumen de Sintaxis y Atajos

| Comando | Propósito |
|---------|-----------|
| `SELECT * FROM tabla;` | Todas las columnas, todos los registros |
| `SELECT * FROM tabla LIMIT n;` | Primeros n registros |
| `SELECT * FROM tabla LIMIT n OFFSET m;` | Paginación |
| `ALTER TABLE tabla ALTER COLUMN col TYPE tipo;` | Cambiar tipo de columna |

| Atajo (Mac/Win) | Función |
|----------------|---------|
| `⌘↵` / `Ctrl+Enter` | Ejecutar |
| `⌘R` / `Ctrl+R` | Refrescar vista |
| `⌘⇧F` / `Ctrl+Shift+F` | Formatear SQL |
| `⌘/` / `Ctrl+/` | Comentar línea |

---

## Filosofía de Diseño: SQL vs NoSQL (Reflexión)

| Aspecto | SQL (PostgreSQL) | NoSQL (MongoDB) |
|---------|------------------|-----------------|
| **Estructura** | Definida antes de insertar | Flexible, se define sobre la marcha |
| **Cambios** | Requieren migraciones | Se agregan campos sin restricciones |
| **Seguridad de datos** | Alta (tipos, límites, constraints) | Baja (depende del desarrollador) |
| **Flexibilidad** | Baja | Alta |

**Posición del instructor:**
> *"En lo personal, a mí me gusta tener bien estructurados mis datos antes de empezar a trabajar con bases de datos."*

**Ventaja de SQL:** Las restricciones previenen errores. Un `VARCHAR(10)` evitará que alguien inserte 1000 caracteres accidentalmente.

---

## Frases Clave del Instructor

> *"Lo bonito de las bases de datos relacionales es que ustedes van definiendo los límites de sus tablas y de su base de datos en general."*

> *"Si ustedes llegan y dicen 'sabes que la verdad es que 100 es mucho, voy a ponerlo en 5', aquí voy a tener un error porque hay valores que no cabrían."*

> *"Esto no le gusta a mucha gente, pero en lo personal a mí me gusta tener bien estructurados mis datos."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Comando principal** | `SELECT` |
| **Comodín de columnas** | `*` (asterisco) = todas las columnas |
| **Limitar resultados** | `LIMIT n` |
| **Paginación** | `LIMIT n OFFSET m` |
| **Ver estructura** | Interfaz visual o `\d` |
| **Modificar columna** | `ALTER TABLE ... ALTER COLUMN ... TYPE` |
| **Expansión** | ✅ Siempre segura (ej. 10→100) |
| **Reducción** | ⚠️ Solo si los datos existentes caben |
| **Próxima sesión** | Funciones avanzadas de SELECT (COUNT, LIKE, agregaciones) |

---

> **Tip Final del DBA Senior:** 
> 
> El `SELECT` es el comando que usarán 100 veces al día. Domínenlo bien. Un DBA senior no es alguien que sabe comandos raros, es alguien que tiene los fundamentos tan internalizados que puede construir consultas complejas sin pensarlo dos veces.
> 
> **Regla de oro antes de modificar estructura:**
> 1. Hacer backup (físico o mental)
> 2. Verificar datos existentes (`SELECT` con condiciones relevantes)
> 3. Evaluar si la operación es reversible
> 4. En producción: pedir revisión de otro DBA
> 
> **Próxima clase:** Operadores `LIKE` para búsquedas parciales, `COUNT` para agregaciones, y funciones más divertidas de `SELECT`.