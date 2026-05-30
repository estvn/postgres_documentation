# Introducción a Subqueries — Consultas dentro de Consultas

**Objetivos:**

- Comprender qué es una subquery (subconsulta)
- Identificar dónde se pueden colocar subqueries (SELECT, FROM, WHERE, HAVING)
- Reconocer el problema de rendimiento de las subqueries en tablas grandes
- Aprender a usar subqueries en la cláusula `FROM` con alias obligatorios
- Diferenciar entre soluciones eficientes y subqueries como "último recurso"

---

## ¿Qué es una Subquery?

> *"Un subquery no es más que un query que se ejecuta dentro de otro query."*

### Definición simple

Una subquery es un `SELECT` anidado dentro de otro `SELECT`, `INSERT`, `UPDATE` o `DELETE`.

```sql
-- Subquery dentro de WHERE (ejemplo conceptual)
SELECT * FROM users 
WHERE country IN (SELECT DISTINCT country FROM users WHERE followers > 1000);
```

### Analogía

| Concepto | Analogía |
|----------|----------|
| Query principal | La receta principal |
| Subquery | Un paso dentro de la receta que requiere su propio procedimiento |

---

## Dónde se Pueden Usar Subqueries

| Cláusula | ¿Se puede usar subquery? | Ejemplo |
|----------|-------------------------|---------|
| `SELECT` | ✅ Sí | `SELECT (SELECT COUNT(*) FROM orders) AS total_orders FROM users` |
| `FROM` | ✅ Sí | `SELECT * FROM (SELECT * FROM users) AS sub` |
| `WHERE` | ✅ Sí | `WHERE id IN (SELECT user_id FROM orders)` |
| `HAVING` | ✅ Sí | `HAVING COUNT(*) > (SELECT AVG(count) FROM ...)` |
| `JOIN` | ✅ Sí (como tabla derivada) | `JOIN (SELECT * FROM orders) AS o ON ...` |

> *"En cualquier parte donde ustedes pueden seleccionar una columna, básicamente pueden colocar un subquery."*

---

## Ejemplo 1: Subquery en FROM

### El problema

Queremos trabajar con los dominios de email como si fueran una tabla.

### Solución con subquery

```sql
SELECT * 
FROM (
    SELECT 
        email,
        SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain
    FROM users
) AS email_domains;
```

**Resultado:** Una "tabla virtual" con columnas `email` y `domain`.

### ¿Cómo funciona?

```
Paso 1: Se ejecuta la subquery interna
        ↓
SELECT email, SUBSTRING(...) AS domain FROM users
        ↓
Paso 2: Se genera una tabla virtual llamada "email_domains"
        ↓
Paso 3: El query externo selecciona de esa tabla virtual
```

### Regla importante: El alias es obligatorio

```sql
-- ❌ Incorrecto (falta alias)
SELECT * FROM (SELECT * FROM users);

-- ✅ Correcto (con alias)
SELECT * FROM (SELECT * FROM users) AS mi_tabla;
```

> *"PostgreSQL me va a pedir que le ponga un alias a esta nueva tabla virtual. Es obligatorio."*

---

## Ejemplo 2: Subquery en FROM con Agregaciones

```sql
SELECT 
    domain, 
    COUNT(*) AS total
FROM (
    SELECT 
        SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain
    FROM users
) AS email_domains
GROUP BY domain
ORDER BY total DESC;
```

### Desglose

| Nivel | Query | Resultado |
|-------|-------|-----------|
| **Interno** | `SELECT domain FROM users` | Lista de dominios (con duplicados) |
| **Externo** | `SELECT domain, COUNT(*) ... GROUP BY domain` | Conteo por dominio |

---

## Problema de Rendimiento: El "Peligro" de las Subqueries

> *"Usar subqueries es un poder que requiere una gran responsabilidad."*

### ¿Qué pasa con tablas grandes?

| Situación | Comportamiento | Impacto |
|-----------|---------------|---------|
| Tabla pequeña (ej. 1,000 filas) | Subquery se ejecuta ~1,000 veces | Bajo (imperceptible) |
| Tabla grande (ej. 1,000,000 filas) | Subquery se ejecuta ~1,000,000 veces | **Muy alto** (puede colapsar la DB) |

### Explicación visual

```
Query externo:  SELECT * FROM users WHERE country = (SUBQUERY)
                          ↓
             Por cada fila de users (1M)
                          ↓
             Se ejecuta el SUBQUERY (1M veces)
                          ↓
             Si el SUBQUERY es lento → DESASTRE
```

> *"Si la tabla tuviera 1 millón de registros, el subquery se va a ejecutar 1 millón de veces. Si esa consulta es pesada, técnicamente van a hacer un consumo muy fuerte de la base de datos."*

---

## Subquery en FROM: Caso Particular

### ¿Es eficiente una subquery en FROM?

| Ubicación | Comportamiento | ¿Cuándo usar? |
|-----------|----------------|----------------|
| `FROM` | Se ejecuta **una sola vez** para crear la tabla virtual | ✅ Aceptable |
| `WHERE` (por fila) | Se ejecuta **por cada fila** evaluada | ⚠️ Potencialmente peligroso |

> *"En este caso no está tan terrible porque está dentro del FROM, no en el WHERE. Se ejecuta una sola vez para crear la tabla virtual."*

---

## Alternativas Más Eficientes

| Problema | Solución ineficiente (subquery) | Solución eficiente |
|----------|-------------------------------|-------------------|
| Contar por dominio | Subquery en FROM | `GROUP BY` directo en la tabla original |
| Filtrar por máximo | Subquery en WHERE | `ORDER BY` + `LIMIT` o `MAX()` |
| Datos repetidos | Subquery en SELECT | `JOIN` o `WITH` (CTE) |

### Ejemplo: Mejor que subquery en FROM

```sql
-- En lugar de subquery en FROM para conteo por dominio
-- ✅ Mejor: GROUP BY directo
SELECT 
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain,
    COUNT(*) AS total
FROM users
GROUP BY domain;
```

---

## El Alias: Detalle Crucial

### ¿Qué pasa si olvidas el alias?

```sql
-- ❌ Error
SELECT * FROM (SELECT * FROM users);
```

**Mensaje de error:**
```
ERROR: subquery in FROM must have an alias
```

### Alias correcto

```sql
-- ✅ Correcto
SELECT * FROM (SELECT * FROM users) AS my_table;

-- También válido (AS es opcional en algunos motores)
SELECT * FROM (SELECT * FROM users) my_table;
```

> *"La subquery en FROM requiere un alias obligatoriamente."*

---

## Ejemplo Completo: Dominios con Subquery

### Crear la tabla virtual de dominios

```sql
SELECT 
    domain,
    COUNT(*) AS total
FROM (
    SELECT 
        SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain
    FROM users
) AS email_domains
GROUP BY domain
HAVING COUNT(*) > 1
ORDER BY total DESC;
```

### ¿Por qué usaríamos esto en lugar de GROUP BY directo?

| Razón | ¿Válida? |
|-------|----------|
| Aprendizaje / demostración | ✅ Sí |
| Necesitas reutilizar la tabla virtual varias veces | ✅ Sí (con CTE o subquery repetida) |
| Rendimiento en tabla grande | ❌ No (GROUP BY directo es mejor) |

---

## Frases Clave del Instructor

> *"Un subquery no es más que un query que se ejecuta dentro de otro query."*

> *"Usar subqueries es un poder que requiere una gran responsabilidad."*

> *"Si la tabla tuviera 1 millón de registros, el subquery se va a ejecutar 1 millón de veces."*

> *"En este caso no está tan terrible porque está dentro del FROM, no en el WHERE."*

> *"Una de las formas de evitar este problema sería crear una vista materializada o una tabla temporal."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Definición** | Query dentro de otro query |
| **Ubicaciones posibles** | SELECT, FROM, WHERE, HAVING |
| **Subquery en FROM** | Crea una "tabla virtual" |
| **Alias en FROM** | ✅ Obligatorio (`AS nombre`) |
| **Rendimiento** | Subqueries pueden ser ineficientes en tablas grandes |
| **Peligro** | Subquery en WHERE puede ejecutarse millones de veces |
| **Alternativas** | GROUP BY directo, JOIN, CTE, vistas materializadas |

---

> **Tip Final del DBA Senior:**
>
> Las subqueries son una herramienta poderosa, pero como dice el instructor, "requieren una gran responsabilidad".
>
> **Mi regla de oro:** 
> - Usa subqueries en `FROM` o `SELECT` para simplificar la lectura
> - Evita subqueries en `WHERE` que dependan de la fila actual (correlacionadas)
> - Para tablas grandes (>100k filas), prefiere `JOIN` o `WITH` (CTE)
>
> **Ejemplo de subquery peligrosa:**
> ```sql
> -- Cada una de las 1M filas ejecuta la subquery
> SELECT * FROM users u1
> WHERE followers > (SELECT AVG(followers) FROM users u2 WHERE u2.country = u1.country);
> ```
>
> **Alternativa eficiente:** CTE con ventana
> ```sql
> WITH country_avg AS (
>     SELECT country, AVG(followers) AS avg_followers
>     FROM users
>     GROUP BY country
> )
> SELECT u.*, ca.avg_followers
> FROM users u
> JOIN country_avg ca ON u.country = ca.country
> WHERE u.followers > ca.avg_followers;
> ```
>
> **Próxima clase:** Tarea práctica para reforzar todo lo aprendido en esta sección. Prepárense para aplicar GROUP BY, HAVING, funciones agregadas, y ahora subqueries en un ejercicio integrador.