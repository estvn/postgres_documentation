# Consultas con 4 Tablas — Normalización de Idiomas y Buenas Prácticas con Alias

**Objetivos:**

- Implementar una consulta con 4 tablas relacionadas (countrylanguage, language, country, continent)
- Reemplazar texto directo (`Language`) por la relación normalizada (`language_id`)
- Utilizar alias descriptivos para mejorar la legibilidad en consultas complejas
- Comprender la importancia de la normalización en bases de datos
- Aplicar la estrategia de construcción incremental de consultas

---

## La Tarea: Usar la Tabla `language` Normalizada

### Problema identificado

En la consulta anterior se usaba `A.Language` (texto) directamente desde `countrylanguage`:

```sql
-- ❌ Consulta anterior (usando texto directamente)
SELECT DISTINCT A.Language, C.name AS continent_name
FROM countrylanguage A
INNER JOIN country B ON A.CountryCode = B.Code
INNER JOIN continent C ON B.Continent = C.code
WHERE A.IsOfficial = true;
```

### Problema de diseño

> *"Esta columna Language está altamente duplicada. Si por alguna razón 'Spanish' estaba mal escrito, tendríamos que corregirlo en todo el lugar, en lugar de cambiar solo una vez."*

### La solución: Usar la tabla `language`

Ya tenemos la tabla `language` normalizada:

| code | name |
|------|------|
| 1 | Dutch |
| 2 | English |
| 3 | Spanish |
| ... | ... |

---

## Consulta con 4 Tablas (Solución)

### Estructura de relaciones

```
countrylanguage (CL) ──┬── language (L) [language_id = L.code]
                       │
                       └── country (C) [CountryCode = C.Code]
                                      │
                                      └── continent (CN) [C.Continent = CN.code]
```

### Consulta completa normalizada

```sql
SELECT DISTINCT 
    L.name AS language_name,
    CN.name AS continent_name
FROM countrylanguage CL
INNER JOIN language L ON CL.language_id = L.code
INNER JOIN country C ON CL.CountryCode = C.Code
INNER JOIN continent CN ON C.Continent = CN.code
WHERE CL.IsOfficial = true
ORDER BY CN.name, L.name;
```

**Resultado:** Mismo que antes, pero ahora `language_name` viene de la tabla normalizada.

---

## El Desafío de las 4 Tablas: Alias Descriptivos

### El problema con alias simples (A, B, C, D)

> *"Cuando son 1 o 2 tablas, A, B, C funciona. Pero con una cuarta tabla, mi mente ya no lo puede manejar sin confusión."*

| Número de tablas | Alias simples (A, B, C) | Alias descriptivos |
|------------------|------------------------|-------------------|
| 2 tablas | ✅ Fácil | ✅ También funciona |
| 3 tablas | ⚠️ Puede confundir | ✅ Recomendado |
| 4+ tablas | ❌ Muy confuso | ✅ Obligatorio |

### Solución: Usar alias descriptivos

```sql
-- En lugar de:
FROM countrylanguage A
INNER JOIN language B ON A.language_id = B.code
INNER JOIN country C ON A.CountryCode = C.Code
INNER JOIN continent D ON C.Continent = D.code

-- Usar nombres descriptivos:
FROM countrylanguage cl
INNER JOIN language l ON cl.language_id = l.code
INNER JOIN country c ON cl.CountryCode = c.Code
INNER JOIN continent cn ON c.Continent = cn.code
```

### Ejemplo de alias comunes

| Tabla | Alias sugerido | Alternativas |
|-------|----------------|--------------|
| `countrylanguage` | `cl` | `lang_country`, `clang` |
| `language` | `l` | `lang`, `lng` |
| `country` | `c` | `co`, `ctry` |
| `continent` | `cn` | `cont`, `ct` |

---

## Comparativa de Enfoques

### Consulta original (sin normalización)

```sql
SELECT DISTINCT 
    A.Language, 
    C.name AS continent_name
FROM countrylanguage A
INNER JOIN country B ON A.CountryCode = B.Code
INNER JOIN continent C ON B.Continent = C.code
WHERE A.IsOfficial = true;
```

### Consulta normalizada (con 4 tablas)

```sql
SELECT DISTINCT 
    l.name AS language_name,
    cn.name AS continent_name
FROM countrylanguage cl
INNER JOIN language l ON cl.language_id = l.code
INNER JOIN country c ON cl.CountryCode = c.Code
INNER JOIN continent cn ON c.Continent = cn.code
WHERE cl.IsOfficial = true;
```

### Ventajas de la versión normalizada

| Ventaja | Explicación |
|---------|-------------|
| **Consistencia** | El nombre del idioma está en un solo lugar |
| **Mantenibilidad** | Cambiar 'Spanish' a 'Castellano' es una actualización |
| **Integridad** | No puede haber 'Spanich' mal escrito |
| **Rendimiento** | Índices sobre enteros (`language_id`) son más rápidos |

---

## Estrategia de Construcción Paso a Paso

### Cómo abordar queries complejos

> *"Cuando ustedes están trabajando con queries que ya tienen este nivel de complejidad, vayan paso por paso. No traten de atacar todo el problema de una sola vez."*

| Paso | Query | Verificar |
|------|-------|-----------|
| 1 | `SELECT * FROM countrylanguage WHERE isofficial = true` | ¿Idiomas oficiales? |
| 2 | Agregar `JOIN language` | ¿Los nombres son correctos? |
| 3 | Agregar `JOIN country` | ¿Los códigos coinciden? |
| 4 | Agregar `JOIN continent` | ¿Los continentes son correctos? |
| 5 | Agregar `DISTINCT` | ¿Sin duplicados? |
| 6 | Agregar `ORDER BY` | ¿Orden correcto? |

### Ejemplo de construcción incremental

```sql
-- Paso 1: Base
SELECT * FROM countrylanguage WHERE isofficial = true LIMIT 5;

-- Paso 2: Con language
SELECT l.name, cl.* 
FROM countrylanguage cl 
JOIN language l ON cl.language_id = l.code 
LIMIT 5;

-- Paso 3: Con country
SELECT l.name, c.name AS country 
FROM countrylanguage cl 
JOIN language l ON cl.language_id = l.code 
JOIN country c ON cl.countrycode = c.code 
LIMIT 5;

-- Paso 4: Con continent (completo)
SELECT DISTINCT l.name, cn.name AS continent
FROM countrylanguage cl 
JOIN language l ON cl.language_id = l.code 
JOIN country c ON cl.countrycode = c.code 
JOIN continent cn ON c.continent = cn.code
WHERE cl.isofficial = true;
```

---

## Múltiples Caminos a la Misma Solución

### Filosofía del instructor

> *"Hay muchos caminos para llegar a la misma solución. Si ustedes lo hicieron de otra forma, eso también está bien. Mientras tenga un resultado similar, ese era el objetivo."*

### Ejemplo de variaciones válidas

```sql
-- Variación 1: Usando INNER JOIN explícito
SELECT DISTINCT l.name, cn.name
FROM countrylanguage cl
INNER JOIN language l ON cl.language_id = l.code
INNER JOIN country c ON cl.countrycode = c.code
INNER JOIN continent cn ON c.continent = cn.code
WHERE cl.isofficial = true;

-- Variación 2: Usando JOIN sin INNER (equivalente)
SELECT DISTINCT l.name, cn.name
FROM countrylanguage cl
JOIN language l ON cl.language_id = l.code
JOIN country c ON cl.countrycode = c.code
JOIN continent cn ON c.continent = cn.code
WHERE cl.isofficial = true;

-- Variación 3: Diferente orden de JOINs (equivalente)
SELECT DISTINCT l.name, cn.name
FROM language l
JOIN countrylanguage cl ON l.code = cl.language_id
JOIN country c ON cl.countrycode = c.code
JOIN continent cn ON c.continent = cn.code
WHERE cl.isofficial = true;
```

---

## Frases Clave del Instructor

> *"La tarea: en lugar de usar A.Language, usen una relación con la tabla language."*

> *"Cuando son 1 o 2 tablas, mi mente lo puede manejar. Pero con una cuarta tabla, ya complica. Usen nombres descriptivos."*

> *"Cuando trabajen con queries complejos, vayan paso por paso. No traten de atacar todo el problema de una sola vez."*

> *"Hay muchos caminos para llegar a la misma solución. Si lo hicieron de otra forma, eso también está bien."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Tarea** | Reemplazar `A.Language` por relación normalizada con `language` |
| **Tablas involucradas** | countrylanguage, language, country, continent |
| **Número de JOINs** | 3 (language, country, continent) |
| **Alias recomendados** | cl, l, c, cn (descriptivos) |
| **Estrategia** | Construcción incremental paso a paso |
| **Filosofía** | Múltiples caminos a la misma solución |
| **Próxima clase** | Última tarea y cierre de la sección |

---

> **Tip Final del DBA Senior:**
>
> La normalización que estamos aplicando a `countrylanguage` es el mismo patrón que usamos para `continent`. Esta es una de las tareas más comunes en la vida real:
>
> **Migración de texto a ID (pasos):**
> ```sql
> -- 1. Crear tabla normalizada
> CREATE TABLE language (code SERIAL PRIMARY KEY, name TEXT UNIQUE);
>
> -- 2. Poblar con valores únicos
> INSERT INTO language (name) SELECT DISTINCT language FROM countrylanguage;
>
> -- 3. Agregar columna FK
> ALTER TABLE countrylanguage ADD COLUMN language_id INTEGER;
>
> -- 4. Migrar datos
> UPDATE countrylanguage cl SET language_id = l.code FROM language l WHERE cl.language = l.name;
>
> -- 5. Hacer NOT NULL y añadir FK
> ALTER TABLE countrylanguage ALTER COLUMN language_id SET NOT NULL;
> ALTER TABLE countrylanguage ADD FOREIGN KEY (language_id) REFERENCES language(code);
>
> -- 6. (Opcional) Eliminar columna vieja
> ALTER TABLE countrylanguage DROP COLUMN language;
> ```
>
> **Sobre alias en consultas complejas:** Esta es una de las mejores prácticas que puedo recomendar. En mi equipo, tenemos un estándar:
> - Tablas principales: `c` (customers), `o` (orders), `p` (products)
> - Tablas intermedias: `co` (customer_orders), `op` (order_products)
> - Tablas de referencia: `cat` (categories), `stat` (statuses)
>
> La legibilidad del código SQL es tan importante como su correctitud. Alguien más (o tú mismo en 6 meses) debería poder entender la consulta.
>
> **Próxima clase:** Cierre de la sección de JOINs con un ejercicio integrador que combina todo lo aprendido.