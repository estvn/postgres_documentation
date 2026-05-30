# Consultas Complejas con Múltiples JOINs y Subqueries — Idiomas Oficiales por Continente

**Objetivos:**

- Descomponer problemas complejos en pasos más pequeños y manejables
- Construir consultas con múltiples JOINs (3+ tablas)
- Aplicar filtros con `WHERE` (ej. `IsOfficial = true`)
- Utilizar subqueries para agregar resultados intermedios
- Identificar problemas de normalización (columna `Language` duplicada)

---

## El Problema: Idiomas Oficiales por Continente

### Pregunta de negocio

> *"¿Cuáles son los idiomas oficiales que se hablan por continente?"*

### Tablas involucradas

| Tabla | Rol | Columnas clave |
|-------|-----|----------------|
| `countrylanguage` | Idiomas por país | `CountryCode`, `Language`, `IsOfficial` |
| `country` | Países | `Code`, `Continent` (código numérico) |
| `continent` | Continentes | `code`, `name` |

### Relaciones

```
countrylanguage (A) ──┬── country (B) ──┬── continent (C)
                      │                 │
                      │ CountryCode ────┘ Code
                      └── CountryCode ────┘ (enlace a país)
```

---

## Estrategia: Divide y Vencerás

### Recomendación del instructor

> *"Si les piden un query con muchas relaciones, traten de desmenuzarlo en queries más pequeños y poco a poco vayan creciendo el query. Si intentan hacer todo de un solo, les va a costar más."*

### Pasos sugeridos

| Paso | Qué hacemos | Resultado |
|------|-------------|-----------|
| 1 | Idiomas oficiales | `SELECT * FROM countrylanguage WHERE IsOfficial = true` |
| 2 | + Unir con country | Agregar `JOIN country` para tener el continente (código) |
| 3 | + Unir con continent | Agregar `JOIN continent` para tener el nombre del continente |
| 4 | Agrupar | `GROUP BY continent` para contar idiomas |
| 5 | (Opcional) Subquery | Usar subquery para totalizar |

---

## Paso 1: Idiomas Oficiales Solamente

```sql
SELECT *
FROM countrylanguage
WHERE IsOfficial = true;
```

**Resultado:** Todos los idiomas marcados como oficiales.

### Nota sobre valores booleanos

```sql
-- Estas tres formas son equivalentes en PostgreSQL
WHERE IsOfficial = true
WHERE IsOfficial = 't'
WHERE IsOfficial IS TRUE
```

> *"En el caso de valores booleanos, pueden usar `IsOfficial = true` o `IsOfficial IS TRUE`. Da igual."*

---

## Paso 2: Unir con Country (para obtener el continente)

```sql
SELECT 
    A.Language,
    B.Continent
FROM countrylanguage A
INNER JOIN country B ON A.CountryCode = B.Code
WHERE A.IsOfficial = true;
```

**Resultado:** Idiomas oficiales con el código de continente (numérico)

| Language | Continent |
|----------|-----------|
| Dutch | 5 |
| English | 5 |
| Papiamento | 5 |
| ... | ... |

---

## Paso 3: Unir con Continent (para obtener el nombre)

```sql
SELECT 
    A.Language,
    C.name AS continent_name
FROM countrylanguage A
INNER JOIN country B ON A.CountryCode = B.Code
INNER JOIN continent C ON B.Continent = C.code
WHERE A.IsOfficial = true;
```

**Resultado:** Idiomas oficiales con nombre de continente legible

| Language | continent_name |
|----------|----------------|
| Dutch | North America |
| English | North America |
| Papiamento | North America |
| ... | ... |

---

## Paso 4: Eliminar Duplicados (DISTINCT)

### El problema

Un mismo idioma puede ser oficial en múltiples países del mismo continente.

```sql
-- Ejemplo: Español es oficial en varios países de Sudamérica
SELECT DISTINCT A.Language, C.name
FROM countrylanguage A
INNER JOIN country B ON A.CountryCode = B.Code
INNER JOIN continent C ON B.Continent = C.code
WHERE A.IsOfficial = true;
```

**Resultado:** Cada idioma aparece una sola vez por continente.

---

## Paso 5: Contar Idiomas Oficiales por Continente

### Método 1: GROUP BY directo

```sql
SELECT 
    C.name AS continent_name,
    COUNT(DISTINCT A.Language) AS total_idiomas_oficiales
FROM countrylanguage A
INNER JOIN country B ON A.CountryCode = B.Code
INNER JOIN continent C ON B.Continent = C.code
WHERE A.IsOfficial = true
GROUP BY C.name
ORDER BY total_idiomas_oficiales DESC;
```

### Método 2: Subquery (como mostró el instructor)

```sql
-- Subquery interna: obtiene la lista de idiomas oficiales por continente
SELECT * FROM (
    SELECT DISTINCT 
        A.Language,
        C.name AS continent_name
    FROM countrylanguage A
    INNER JOIN country B ON A.CountryCode = B.Code
    INNER JOIN continent C ON B.Continent = C.code
    WHERE A.IsOfficial = true
) AS idiomas_por_continente;

-- Luego, contar y agrupar
SELECT 
    continent_name,
    COUNT(*) AS total_idiomas
FROM (
    SELECT DISTINCT 
        A.Language,
        C.name AS continent_name
    FROM countrylanguage A
    INNER JOIN country B ON A.CountryCode = B.Code
    INNER JOIN continent C ON B.Continent = C.code
    WHERE A.IsOfficial = true
) AS idiomas_por_continente
GROUP BY continent_name
ORDER BY total_idiomas DESC;
```

**Resultado esperado:**

| continent_name | total_idiomas |
|----------------|---------------|
| South America | 7 |
| Europe | 36 |
| Asia | 32 |
| Africa | 28 |
| North America | 6 |
| Central America | 1 |
| Antarctica | 0 |
| Oceania | 14 |

---

## El Problema de Normalización en countrylanguage

### Situación actual

La tabla `countrylanguage` tiene una columna `Language` que contiene texto repetido:

| CountryCode | Language | IsOfficial |
|-------------|----------|------------|
| AFG | Pashto | true |
| AFG | Dari | false |
| ALB | Albanian | true |
| ... | ... | ... |

### ¿Cuál es el problema?

> *"Esta columna está altamente duplicada. Si por alguna razón nos damos cuenta de que 'Spanish' estaba mal escrito, tendríamos que corregirlo en todo el lugar, en lugar de cambiar solo una vez."**

### La solución: Tabla `language` normalizada

Ya creamos la tabla `language`:

| code | name |
|------|------|
| 1 | Dutch |
| 2 | English |
| 3 | Spanish |
| ... | ... |

### Tarea para la próxima clase

> *"Basado en este query, deben evitar usar `A.Language` y deben hacerlo con la relación a la tabla de idiomas que tenemos (`language`)."**

```sql
-- En lugar de usar A.Language (texto)
-- Deben usar L.name (después de JOIN con language)
SELECT 
    C.name AS continent_name,
    COUNT(DISTINCT L.name) AS total_idiomas_oficiales
FROM countrylanguage A
INNER JOIN language L ON A.LanguageId = L.code  -- ← Relación con language
INNER JOIN country B ON A.CountryCode = B.Code
INNER JOIN continent C ON B.Continent = C.code
WHERE A.IsOfficial = true
GROUP BY C.name;
```

---

## Subquery: Explicación Adicional

### ¿Qué es una subquery en FROM?

```sql
SELECT * FROM (SELECT ...) AS alias;
```

### ¿Cómo funciona?

1. **Primero** se ejecuta la subquery interna
2. **El resultado** se comporta como una "tabla virtual"
3. **La consulta externa** trabaja sobre esa tabla virtual

> *"Esto es muy similar a una vista. Solo que la vista queda literalmente como un objeto en la base de datos."*

### Ventajas de usar subqueries

| Ventaja | Explicación |
|---------|-------------|
| **Modularidad** | Puedes construir el query por partes |
| **Legibilidad** | Cada nivel tiene un propósito claro |
| **Depuración** | Puedes ejecutar las partes por separado |
| **Reutilización** | La subquery puede ser convertida a vista después |

---

## Frases Clave del Instructor

> *"Si les piden un query con muchas relaciones, traten de desmenuzarlo en queries más pequeños y poco a poco vayan creciendo el query."*

> *"Si intentan hacer todo de un solo, no digo que no sea posible, pero les va a costar más hasta que estén bien familiarizados con la base de datos."*

> *"Esta columna Language está altamente duplicada. Si está mal escrita, tendríamos que corregirla en todo el lugar."*

> *"Esto es muy similar a una vista. La vista queda literalmente como un objeto en la base de datos."*

> *"La tarea: eviten usar A.Language y háganlo con la relación a la tabla de idiomas (language)."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Problema** | Idiomas oficiales por continente |
| **Tablas involucradas** | countrylanguage, country, continent |
| **Estrategia** | Descomponer en pasos pequeños |
| **JOINs necesarios** | 3 INNER JOINs |
| **Filtro** | `IsOfficial = true` |
| **Eliminar duplicados** | `DISTINCT` o `COUNT(DISTINCT col)` |
| **Subquery** | Para totalizar resultados intermedios |
| **Problema identificado** | columna `Language` desnormalizada |
| **Tarea** | Usar tabla `language` normalizada |

---

> **Tip Final del DBA Senior:**
>
> La estrategia de "divide y vencerás" que muestra el instructor es la misma que uso para consultas complejas en producción.
>
> **Mi flujo de trabajo para este problema:**
>
> ```sql
> -- 1. Empiezo con una tabla, verifico
> SELECT * FROM countrylanguage WHERE isofficial = true LIMIT 10;
> 
> -- 2. Agrego un JOIN, verifico
> SELECT cl.language, c.code 
> FROM countrylanguage cl JOIN country c ON cl.countrycode = c.code 
> WHERE isofficial = true LIMIT 10;
> 
> -- 3. Agrego el segundo JOIN, verifico
> SELECT cl.language, ct.name 
> FROM countrylanguage cl 
> JOIN country c ON cl.countrycode = c.code 
> JOIN continent ct ON c.continent = ct.code 
> WHERE isofficial = true LIMIT 10;
> 
> -- 4. Agrego DISTINCT y cuento
> SELECT ct.name, COUNT(DISTINCT cl.language) 
> FROM countrylanguage cl 
> JOIN country c ON cl.countrycode = c.code 
> JOIN continent ct ON c.continent = ct.code 
> WHERE isofficial = true 
> GROUP BY ct.name;
> ```
>
> **Sobre la desnormalización:** El instructor tiene razón. `Language` como texto es un problema. La tabla `language` que creamos es la solución. En la próxima clase migraremos `countrylanguage` para que use `language_id` en lugar de texto.
>
> **Próxima clase:** Tarea práctica: reescribir la consulta usando la tabla `language` normalizada. También veremos cómo migrar datos existentes.