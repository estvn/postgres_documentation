# Migración de Datos y Normalización — Creando Nuevas Tablas desde Datos Existentes

**Objetivos:**

- Comprender la necesidad de normalizar tablas existentes (crear relaciones a partir de datos repetidos)
- Aprender a migrar datos masivos de una tabla a otra sin exportaciones/importaciones manuales
- Identificar problemas al cambiar tipos de datos (casteo de texto a entero, etc.)
- Utilizar `INSERT INTO ... SELECT` para volcar datos de una tabla a otra
- Implementar cambios de estructura sin perder información existente

---

## El Problema: Cuando la Tabla ya Tiene Datos

### Situación típica en el mundo real

> *"Muchas veces tienen una estructura de tabla perfecta, pero después se dan cuenta de que necesitaron haber creado una relación. Ya tienen la tabla creada, ya tienen la data insertada. ¿Qué hacemos?"*

| Problema | Ejemplo en nuestra base de datos |
|----------|--------------------------------|
| Texto repetido | `Continent` tiene 'Asia', 'Europe', etc. repetidos miles de veces |
| Difícil de actualizar | Cambiar 'North America' a 'America' requiere actualizar miles de filas |
| Sin integridad referencial | Podemos tener 'Central America' (no válido) o 'Africa 2' (basura) |

### La solución: Normalizar

```sql
-- Estado actual (desnormalizado)
country: (Code, Name, Continent)  -- Continent es texto repetido

-- Estado deseado (normalizado)
continent: (id, name)              -- Tabla nueva con valores únicos
country: (Code, Name, continent_id) -- FK a continent
```

---

## Enfoques para Migrar Datos

| Enfoque | Pros | Contras |
|---------|------|---------|
| **Exportar → Importar** | Simple conceptualmente | Lento, propenso a errores, manual |
| **INSERT INTO ... SELECT** | Rápido, atómico, dentro de la BD | Requiere SQL |
| **Crear tabla temporal** | Seguro (puedes verificar antes) | Requiere más pasos |

> *"Puedes hacer una exportación e importación, pero puede ser muy lento, tedioso y propenso a errores. Te voy a enseñar una forma de hacer volcados masivos de información a nuevas tablas."*

---

## Paso 1: Crear la Tabla de Continentes

### Análisis de valores únicos existentes

```sql
-- ¿Qué continentes tenemos actualmente?
SELECT DISTINCT Continent FROM country ORDER BY Continent;
```

**Resultado:**

| Continent |
|-----------|
| Africa |
| Antarctica |
| Asia |
| Europe |
| North America |
| Oceania |
| South America |

### Crear la tabla normalizada

```sql
CREATE TABLE continent (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);
```

| Columna | Tipo | Propósito |
|---------|------|-----------|
| `id` | `SERIAL` | PK numérica auto-incrementable |
| `name` | `VARCHAR(50) NOT NULL UNIQUE` | Nombre del continente (único) |

---

## Paso 2: Migrar Datos a la Nueva Tabla

### INSERT INTO ... SELECT (el comando mágico)

```sql
INSERT INTO continent (name)
SELECT DISTINCT Continent FROM country;
```

### ¿Qué hace este comando?

| Parte | Explicación |
|-------|-------------|
| `INSERT INTO continent (name)` | Destino: tabla `continent`, columna `name` |
| `SELECT DISTINCT Continent FROM country` | Fuente: valores únicos de `Continent` desde `country` |

### Verificar la migración

```sql
-- Ver los continentes insertados
SELECT * FROM continent ORDER BY id;
```

| id | name |
|----|------|
| 1 | Africa |
| 2 | Antarctica |
| 3 | Asia |
| 4 | Europe |
| 5 | North America |
| 6 | Oceania |
| 7 | South America |

---

## Paso 3: Agregar la FK a country

### Añadir columna continent_id

```sql
ALTER TABLE country 
ADD COLUMN continent_id INTEGER REFERENCES continent(id);
```

### Migrar los datos: unir con la tabla de continentes

```sql
UPDATE country 
SET continent_id = continent.id 
FROM continent 
WHERE country.Continent = continent.name;
```

### ¿Cómo funciona este UPDATE?

```sql
-- Explicación conceptual:
-- Por cada fila en country, busca en continent 
-- donde country.Continent = continent.name
-- y asigna ese continent.id a country.continent_id
```

### Verificar la migración

```sql
SELECT 
    country.Code, 
    country.Name, 
    country.Continent AS old_continent,
    continent.name AS new_continent,
    continent.id AS continent_id
FROM country 
JOIN continent ON country.continent_id = continent.id 
LIMIT 5;
```

---

## Paso 4: Limpiar y Establecer Restricciones

### Hacer NOT NULL la nueva columna

```sql
-- Primero, asegurar que no hay NULLs (por si acaso)
UPDATE country SET continent_id = 1 WHERE continent_id IS NULL;

-- Luego, aplicar NOT NULL
ALTER TABLE country 
ALTER COLUMN continent_id SET NOT NULL;
```

### Eliminar la columna vieja (opcional, después de verificar)

```sql
-- ¡Cuidado! Solo después de confirmar que todo funciona
ALTER TABLE country DROP COLUMN Continent;
```

### Crear índice para la FK (mejora rendimiento de JOINs)

```sql
CREATE INDEX idx_country_continent_id ON country (continent_id);
```

---

## Problemas Comunes: Cambio de Tipos de Datos (Casteo)

### El escenario problemático

Imagina que tienes una columna `Population` como `VARCHAR` (texto) pero debería ser `INTEGER`.

```sql
-- Intentar cambiar el tipo directamente
ALTER TABLE city ALTER COLUMN Population TYPE INTEGER;
```

**Posible error:**
```
ERROR: column "Population" cannot be cast automatically to type integer
HINT: Specify a USING expression to perform the conversion.
```

### La solución: USING con casteo

```sql
-- Primero, limpiar datos no numéricos si existen
UPDATE city SET Population = '0' WHERE Population !~ '^[0-9]+$';

-- Luego, castear con USING
ALTER TABLE city 
ALTER COLUMN Population TYPE INTEGER 
USING Population::integer;
```

### El consejo de PostgreSQL

> *"PostgreSQL te dice el tip: 'intenta usar este código'. Te lo copia, lo pegas y ves cómo hacer que funcione."*

---

## Migración de la Tabla de Idiomas (Ejercicio Similar)

### Crear tabla de idiomas

```sql
CREATE TABLE language (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);
```

### Migrar idiomas únicos desde countrylanguage

```sql
INSERT INTO language (name)
SELECT DISTINCT Language FROM countrylanguage;
```

### Modificar countrylanguage para usar la FK

```sql
-- Agregar columna language_id
ALTER TABLE countrylanguage 
ADD COLUMN language_id INTEGER REFERENCES language(id);

-- Migrar datos
UPDATE countrylanguage 
SET language_id = language.id 
FROM language 
WHERE countrylanguage.Language = language.name;

-- Hacer NOT NULL
ALTER TABLE countrylanguage 
ALTER COLUMN language_id SET NOT NULL;

-- (Opcional) Eliminar columna Language vieja
-- ALTER TABLE countrylanguage DROP COLUMN Language;
```

---

## Flujo Completo de Migración (Checklist)

| Paso | Acción | Comando ejemplo |
|------|--------|-----------------|
| 1 | Crear nueva tabla | `CREATE TABLE new_table (id SERIAL PRIMARY KEY, name TEXT UNIQUE)` |
| 2 | Migrar datos únicos | `INSERT INTO new_table (name) SELECT DISTINCT old_col FROM old_table` |
| 3 | Agregar FK a tabla original | `ALTER TABLE old_table ADD COLUMN new_id INTEGER REFERENCES new_table(id)` |
| 4 | Actualizar FK con datos existentes | `UPDATE old_table SET new_id = new_table.id FROM new_table WHERE old_table.old_col = new_table.name` |
| 5 | Verificar integridad | `SELECT * FROM old_table WHERE new_id IS NULL` |
| 6 | Aplicar NOT NULL | `ALTER TABLE old_table ALTER COLUMN new_id SET NOT NULL` |
| 7 | (Opcional) Eliminar columna vieja | `ALTER TABLE old_table DROP COLUMN old_col` |
| 8 | Crear índice para rendimiento | `CREATE INDEX idx_old_table_new_id ON old_table (new_id)` |

---

## Frases Clave del Instructor

> *"Muchas veces tienen una estructura de tabla perfecta, pero después se dan cuenta de que necesitaron haber creado una relación. Ya tienen la tabla creada, ya tienen la data insertada. ¿Qué hacemos?"*

> *"Puedes hacer una exportación e importación, pero puede ser muy lento, tedioso y propenso a errores."*

> *"PostgreSQL te dice el tip: 'intenta usar este código'. Te lo copia, lo pegas y ves cómo hacer que funcione."*

> *"Esta sesión es muy educativa porque si bien no pasa tan frecuentemente, pasa. Y cuando pase, ustedes ya van a saber cómo tener opciones para hacerlo."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Nivel** | Intermedio |
| **Problema principal** | Normalizar tablas que ya tienen datos |
| **Comando clave** | `INSERT INTO ... SELECT ...` |
| **Migración de FK** | `UPDATE ... SET ... FROM ... WHERE ...` |
| **Cambio de tipo de dato** | `ALTER COLUMN ... TYPE ... USING ...::tipo` |
| **Eliminación segura de columna** | Verificar primero, luego `DROP COLUMN` |
| **Próxima sección** | Creación de tablas desde cero, diseño completo |

---

> **Tip Final del DBA Senior:**
>
> La migración de datos es una de las tareas más comunes en mi día a día. El patrón `INSERT INTO ... SELECT` es increíblemente poderoso.
>
> **Ejemplo real que uso frecuentemente:**
> ```sql
> -- Crear tabla de auditoría a partir de logs
> CREATE TABLE audit_summary AS 
> SELECT 
>     DATE(created_at) AS date,
>     action,
>     COUNT(*) AS total,
>     COUNT(DISTINCT user_id) AS unique_users
> FROM audit_log
> GROUP BY DATE(created_at), action;
> ```
>
> **Sobre el cambio de tipos:** Siempre verifico los datos problemáticos ANTES de castear:
> ```sql
> -- Encontrar valores no numéricos
> SELECT population FROM city WHERE population !~ '^[0-9]+$';
> 
> -- Corregir o eliminar problemáticos
> UPDATE city SET population = '0' WHERE population !~ '^[0-9]+$';
> 
> -- Ahora sí, castear
> ALTER TABLE city ALTER COLUMN population TYPE INTEGER USING population::integer;
> ```
>
> **Próxima clase:** Vamos a construir una base de datos desde cero. Aplicaremos todo lo aprendido: diseño de tablas, relaciones, constraints, índices. El proyecto final del curso.