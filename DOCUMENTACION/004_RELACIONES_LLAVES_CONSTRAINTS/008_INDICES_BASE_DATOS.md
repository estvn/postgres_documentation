# Introducción a Índices en Bases de Datos

**Objetivos:**

- Comprender qué son los índices y para qué sirven
- Visualizar el problema de rendimiento sin índices (búsqueda secuencial)
- Entender cómo los índices aceleran las consultas
- Identificar cuándo los índices NO se pueden usar (funciones, LIKE)
- Reconocer que los índices son una compensación (velocidad vs espacio/escritura)

---

## El Problema: Búsqueda sin Índice

### Analogía del fichero físico

> *"Imagínense que su base de datos es un archivador lleno de pequeñas tarjetas con registros. Si les piden el registro de Pedro, van a tener que revisar tarjeta por tarjeta hasta encontrar a Pedro."*

```
┌─────────────────────────────────────────────────────────┐
│  ARCHIVADOR (TABLA)                                     │
│  ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐      │
│  │ Ana │ │ Luis│ │ Pedro│ │ Maria│ │ Juan│ │ Sofia│      │
│  └─────┘ └─────┘ └─────┘ └─────┘ └─────┘ └─────┘      │
│     ↑        ↑        ↑                                 │
│     └────────┴────────┘                                │
│           Búsqueda secuencial                          │
│           (revisar una por una)                        │
└─────────────────────────────────────────────────────────┘
```

### ¿Qué hace la base de datos sin índice?

| Operación | Comportamiento |
|-----------|----------------|
| `SELECT * FROM users WHERE name = 'Pedro'` | Escanea **TODAS** las filas una por una |
| Tiempo con 1,000 filas | Milisegundos (imperceptible) |
| Tiempo con 1,000,000 filas | Segundos o minutos |
| Tiempo con 100,000,000 filas | Horas (impracticable) |

> *"Si son millones de registros, la consulta va a ir a todos los registros desde el primero hasta el último."*

---

## La Solución: Índices

### ¿Qué es un índice?

Un índice es una estructura de datos auxiliar que permite a la base de datos encontrar filas rápidamente sin tener que escanear toda la tabla.

### Analogía del índice de un libro

| Sin índice (tabla completa) | Con índice |
|----------------------------|------------|
| Leer el libro completo cada vez | Ir al índice, buscar la página, ir directo |
| O(1,000) por consulta | O(10) por consulta |

### Representación visual

```
TABLA USERS (datos)                    ÍNDICE por name
┌────┬────────┐                        ┌────────┬─────┐
│ id │ name   │                        │ name   │ id  │
├────┼────────┤                        ├────────┼─────┤
│ 1  │ Ana    │                        │ Ana    │ 1   │
│ 2  │ Luis   │                        │ Carlos │ 5   │
│ 3  │ Pedro  │                        │ Luis   │ 2   │
│ 4  │ Maria  │                        │ Maria  │ 4   │
│ 5  │ Carlos │                        │ Pedro  │ 3   │
│ 6  │ Sofia  │                        │ Sofia  │ 6   │
└────┴────────┘                        └────────┴─────┘
                                          (ordenado alfabéticamente)
```

> *"El índice le dice a la base de datos: 'prepárate porque te voy a hacer consultas pesadas en esta columna'."*

---

## Tipos de Índices

### Según su estructura

| Tipo de índice | Descripción | Velocidad |
|----------------|-------------|-----------|
| **B-Tree** (por defecto) | Árbol balanceado, bueno para igualdad y rangos | Muy rápida |
| **Hash** | Solo igualdad, más rápida que B-Tree | Muy rápida (igualdad) |
| **GIN** | Para búsqueda de texto completo, arrays, JSON | Variable |
| **GiST** | Para datos geométricos, rangos | Variable |

> **En PostgreSQL:** El índice por defecto es `USING BTREE`.

### Según su unicidad

| Tipo | Propósito | Ejemplo |
|------|-----------|---------|
| **Índice único** | Garantiza unicidad + acelera búsquedas | `UNIQUE (email)` |
| **Índice no único** | Solo acelera búsquedas | `CREATE INDEX idx_name ON users (name)` |

### Beneficio adicional del índice único

> *"Cuando crean un índice único, la base de datos sabe que tan pronto encuentre un registro ya no va a buscar más, porque sabe que no hay duplicados."*

| Sin UNIQUE | Con UNIQUE |
|------------|------------|
| Sigue buscando después de encontrar el primero | Se detiene al encontrar el primero |

---

## Cuándo los Índices NO se Usan

### Problema común: LIKE con comodín al inicio

```sql
-- ✅ Usa índice (empieza con patrón fijo)
SELECT * FROM users WHERE name LIKE 'Pedro%';

-- ❌ NO usa índice (comodín al inicio)
SELECT * FROM users WHERE name LIKE '%edro%';

-- ❌ NO usa índice (comodín al inicio)
SELECT * FROM users WHERE name LIKE '%dro';
```

### Problema: Funciones sobre la columna indexada

```sql
-- Si hay índice en name, esto NO lo usa
SELECT * FROM users WHERE UPPER(name) = 'PEDRO';

-- Para que use índice, crear índice funcional
CREATE INDEX idx_users_upper_name ON users (UPPER(name));
```

> *"Si tenemos un índice en el nombre pero usamos funciones como LIKE o expresiones regulares, eso puede evitar que usemos el índice."*

### Problema: Tipos de datos incompatibles

```sql
-- Si name es VARCHAR pero comparamos con número
SELECT * FROM users WHERE name = 123;  -- Casting, probablemente no usa índice
```

---

## Creación de Índices en PostgreSQL

### Sintaxis básica

```sql
CREATE INDEX nombre_idx ON nombre_tabla (columna);
```

### Ejemplos prácticos

```sql
-- Índice simple en columna
CREATE INDEX idx_country_code ON country (Code);

-- Índice único (como PRIMARY KEY pero más flexible)
CREATE UNIQUE INDEX idx_unique_email ON users (email);

-- Índice compuesto (múltiples columnas)
CREATE INDEX idx_name_lastname ON users (last_name, first_name);

-- Índice funcional (para búsquedas case-insensitive)
CREATE INDEX idx_lower_email ON users (LOWER(email));
```

---

## Compensaciones (Trade-offs) de los Índices

### Lo que ganamos

| Beneficio | Explicación |
|-----------|-------------|
| **SELECT más rápidos** | Búsquedas por columnas indexadas son muy rápidas |
| **ORDER BY más rápido** | Si el índice está ordenado, evita ordenar aparte |
| **UNIQUE garantizado** | Los índices únicos mantienen integridad |

### Lo que perdemos

| Costo | Explicación |
|-------|-------------|
| **Espacio en disco** | El índice es una estructura adicional (puede ser tan grande como la tabla) |
| **INSERT/UPDATE/DELETE más lentos** | Cada modificación debe actualizar también los índices |
| **Mantenimiento** | Índices pueden fragmentarse, requieren `REINDEX` |

> **Regla de oro:** Indexa las columnas que usas frecuentemente en `WHERE`, `JOIN` y `ORDER BY`. No indexes todo "por si acaso".

---

## Cuándo Crear un Índice

| Situación | ¿Crear índice? | Explicación |
|-----------|----------------|-------------|
| `WHERE columna = valor` (alta cardinalidad) | ✅ Sí | Pocos registros coinciden |
| `WHERE columna = valor` (baja cardinalidad, ej. sexo) | ❌ No | El índice no ayuda mucho |
| `WHERE columna LIKE 'texto%'` | ✅ Sí | Búsqueda por prefijo |
| `WHERE columna LIKE '%texto'` | ❌ No | El índice no se usa |
| Columnas que cambian mucho (alta frecuencia de UPDATE) | ⚠️ Evaluar | El costo de mantener el índice puede ser alto |
| Tablas pequeñas (< 10,000 filas) | ❌ No | El escaneo completo es suficientemente rápido |

---

## Verificación de Índices Existentes

### Ver índices de una tabla

```sql
-- En psql
\d country

-- SQL estándar
SELECT 
    indexname, 
    indexdef 
FROM pg_indexes 
WHERE tablename = 'country';
```

### Ver si una consulta usa un índice

```sql
EXPLAIN SELECT * FROM country WHERE Code = 'MEX';
```

| Tipo de scan | ¿Usa índice? |
|--------------|--------------|
| `Index Scan` | ✅ Sí |
| `Seq Scan` (Sequential Scan) | ❌ No (lee toda la tabla) |

---

## Resumen de Sintaxis

| Comando | Propósito |
|---------|-----------|
| `CREATE INDEX idx_name ON table (col);` | Crear índice estándar |
| `CREATE UNIQUE INDEX idx_name ON table (col);` | Índice único (como UNIQUE constraint) |
| `CREATE INDEX idx_name ON table (col1, col2);` | Índice compuesto |
| `CREATE INDEX idx_name ON table (LOWER(col));` | Índice funcional |
| `DROP INDEX idx_name;` | Eliminar índice |
| `REINDEX INDEX idx_name;` | Reconstruir índice (para optimizar) |

---

## Frases Clave del Instructor

> *"Si son millones de registros, la consulta va a ir a todos los registros desde el primero hasta el último."*

> *"El índice le dice a la base de datos que vaya preparando porque le voy a hacer consultas pesadas en esa columna."*

> *"Si tenemos un índice único, la base de datos sabe que tan pronto encuentra un registro ya no va a buscar más."*

> *"Si usamos funciones como LIKE o expresiones regulares sobre un campo indexado, eso puede evitar que usemos el índice."*

> *"Los índices son sumamente importantes para mejorar la velocidad de consulta."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Problema sin índice** | Búsqueda secuencial (revisar todas las filas) |
| **Índice** | Estructura auxiliar para búsquedas rápidas (como índice de libro) |
| **Tipo por defecto en PostgreSQL** | B-Tree (balanceado, soporta igualdad y rangos) |
| **Índice único** | Unicidad + búsqueda rápida (se detiene al encontrar) |
| **Índice NO se usa con** | `LIKE '%texto'`, funciones en columna, tipos incompatibles |
| **Costo de índices** | Espacio en disco + lentitud en INSERT/UPDATE/DELETE |
| **Próxima clase** | Creación práctica de índices en tablas existentes |

---

> **Tip Final del DBA Senior:**
>
> Los índices son probablemente el tema más importante para el rendimiento de bases de datos después de un buen diseño de esquema.
>
> **Mi estrategia para índices:**
> 1. **Empieza sin índices** (excepto PK y FK necesarias)
> 2. **Monitorea consultas lentas** (PostgreSQL tiene `pg_stat_statements`)
> 3. **Crea índices basados en evidencia**, no en suposiciones
> 4. **Prueba con `EXPLAIN ANALYZE`** antes y después
>
> **Reglas prácticas:**
> - Indexa `FOREIGN KEY` columns (acelera JOINs y mantenimiento)
> - Indexa columnas que usas en `WHERE` con alta cardinalidad
> - Evita índices en columnas que cambian mucho
> - Para `LIKE 'texto%'`, índice B-Tree funciona bien
> - Para búsquedas de texto completo, usa `GIN` con `tsvector`
>
> **Ejemplo de monitoreo:**
> ```sql
> -- Ver consultas más lentas
> SELECT query, calls, total_time, mean_time 
> FROM pg_stat_statements 
> ORDER BY mean_time DESC 
> LIMIT 5;
> ```
>
> **Próxima clase:** Creación práctica de índices en las tablas `country`, `city` y `countrylanguage`. Aprenderemos a usar `CREATE INDEX` y a verificar con `EXPLAIN` que realmente se estén usando.