# Cláusula HAVING — Filtrando Resultados después de GROUP BY

**Objetivos:**

- Comprender la diferencia entre `WHERE` y `HAVING`
- Aplicar `HAVING` para filtrar resultados de funciones agregadas
- Recordar el orden correcto de las cláusulas: `GROUP BY` → `HAVING` → `ORDER BY`
- Utilizar `HAVING` con condiciones como `>`, `<`, y `BETWEEN`
- Resolver problemas prácticos como filtrar países por cantidad de usuarios

---

## El Problema: Filtrar por Funciones Agregadas

### Situación

Tenemos una tabla `users` con una columna `country` (país). Queremos saber:

- ¿Cuántas personas hay en cada país?
- Pero **solo** nos interesan los países con más de 5 usuarios

### Consulta base (sin filtro)

```sql
SELECT country, COUNT(*) AS total
FROM users
GROUP BY country
ORDER BY country;
```

**Resultado (ejemplo):**

| country | total |
|---------|-------|
| Anguila | 4 |
| Monaco | 9 |
| Singapore | 9 |
| Venezuela | 4 |
| ... | ... |

---

## ¿Por qué no funciona WHERE?

### Intento fallido

```sql
-- ❌ Esto NO funciona
SELECT country, COUNT(*) AS total
FROM users
WHERE COUNT(*) > 5
GROUP BY country;
```

**Error:**
```
ERROR: aggregate functions are not allowed in WHERE
```

### ¿Por qué?

| Cláusula | Orden de ejecución | ¿Conoce las funciones agregadas? |
|----------|-------------------|--------------------------------|
| `WHERE` | Antes de `GROUP BY` | ❌ No (aún no se han calculado) |
| `HAVING` | Después de `GROUP BY` | ✅ Sí |

> *"WHERE se ejecuta antes de agrupar. No sabe cuántos hay en cada grupo porque todavía no los ha formado."*

---

## HAVING: La Solución

### Sintaxis correcta

```sql
SELECT country, COUNT(*) AS total
FROM users
GROUP BY country
HAVING COUNT(*) > 5
ORDER BY country;
```

**Resultado:**

| country | total |
|---------|-------|
| Monaco | 9 |
| Singapore | 9 |
| (otros países con >5 usuarios) | ... |

> *"HAVING va después de GROUP BY y antes de ORDER BY."*

---

## Orden Correcto de las Cláusulas

### La estructura completa

```sql
SELECT columnas, FUNCION_AGREGADA(columna)
FROM tabla
WHERE condiciones_filtro (sobre filas individuales)
GROUP BY columnas_agrupadas
HAVING condiciones_filtro (sobre grupos/agregaciones)
ORDER BY columnas [ASC|DESC]
LIMIT n;
```

### Orden de escritura vs orden de ejecución

| Orden de escritura | Orden de ejecución |
|--------------------|--------------------|
| `SELECT` | 5 (último en ejecutarse) |
| `FROM` | 1 |
| `WHERE` | 2 |
| `GROUP BY` | 3 |
| `HAVING` | 4 |
| `ORDER BY` | 6 |
| `LIMIT` | 7 |

> *"Al inicio puede ser un poco difícil memorizar las posiciones, pero con práctica se vuelve segunda naturaleza."*

---

## Ejemplos Prácticos de HAVING

### Ejemplo 1: Países con más de 5 usuarios

```sql
SELECT 
    country, 
    COUNT(*) AS total_usuarios
FROM users
GROUP BY country
HAVING COUNT(*) > 5
ORDER BY total_usuarios DESC;
```

### Ejemplo 2: Países con entre 1 y 5 usuarios (inclusive)

```sql
SELECT 
    country, 
    COUNT(*) AS total_usuarios
FROM users
GROUP BY country
HAVING COUNT(*) BETWEEN 1 AND 5
ORDER BY total_usuarios DESC;
```

### Ejemplo 3: Valores de followers que aparecen más de 10 veces

```sql
SELECT 
    followers, 
    COUNT(*) AS frecuencia
FROM users
GROUP BY followers
HAVING COUNT(*) > 10
ORDER BY frecuencia DESC;
```

### Ejemplo 4: Promedio de following por país (solo países con más de 3 usuarios)

```sql
SELECT 
    country,
    COUNT(*) AS cantidad,
    ROUND(AVG(following), 2) AS avg_following
FROM users
GROUP BY country
HAVING COUNT(*) > 3
ORDER BY avg_following DESC;
```

---

## Comparativa: WHERE vs HAVING

| Aspecto | `WHERE` | `HAVING` |
|---------|---------|----------|
| **Momento de ejecución** | Antes de `GROUP BY` | Después de `GROUP BY` |
| **Filtra sobre** | Filas individuales | Grupos (resultados de agregación) |
| **Puede usar funciones agregadas** | ❌ No | ✅ Sí |
| **Puede usar columnas normales** | ✅ Sí | ✅ Sí (si están en `GROUP BY`) |
| **Ejemplo** | `WHERE age > 18` | `HAVING COUNT(*) > 5` |

### Ejemplo combinado

```sql
-- Primero filtra usuarios mayores de 18 años (WHERE)
-- Luego agrupa por país (GROUP BY)
-- Luego solo muestra países con más de 5 usuarios (HAVING)
SELECT 
    country, 
    COUNT(*) AS total_usuarios
FROM users
WHERE age > 18
GROUP BY country
HAVING COUNT(*) > 5
ORDER BY total_usuarios DESC;
```

---

## Nota sobre Alias en HAVING

### Comportamiento en PostgreSQL

```sql
-- En algunos motores SQL esto funciona
SELECT 
    country, 
    COUNT(*) AS total
FROM users
GROUP BY country
HAVING total > 5;  -- ❌ En PostgreSQL NO funciona

-- En PostgreSQL debes usar la función agregada directamente
SELECT 
    country, 
    COUNT(*) AS total
FROM users
GROUP BY country
HAVING COUNT(*) > 5;  -- ✅ Correcto
```

> *"En alguna base de datos se permite usar el alias en HAVING. En PostgreSQL no lo respeta. No es gran problema."*

---

## Aplicación Práctica: Campaña de Marketing

### Problema de negocio

> *"Queremos lanzar una campaña de marketing, pero solo a países con bastantes usuarios. Si solo hay una persona, ¿para qué vamos a lanzar la campaña?"*

### Solución con HAVING

```sql
-- Países objetivo (más de 5 usuarios)
SELECT 
    country, 
    COUNT(*) AS usuarios,
    ROUND(AVG(followers), 0) AS avg_followers
FROM users
GROUP BY country
HAVING COUNT(*) > 5
ORDER BY usuarios DESC;
```

| country | usuarios | avg_followers |
|---------|----------|---------------|
| Monaco | 9 | 2,500 |
| Singapore | 9 | 2,600 |
| ... | ... | ... |

---

## Frases Clave del Instructor

> *"HAVING es un comando muy útil que trabaja de la mano con GROUP BY."*

> *"Si yo estoy mezclando una función agregada más una columna, significa que necesito un GROUP BY."*

> *"HAVING va después de GROUP BY y antes de ORDER BY."*

> *"Al inicio puede ser un poco difícil memorizar las posiciones, pero con práctica se vuelve segunda naturaleza."*

> *"En alguna base de datos se permite usar el alias en HAVING. En PostgreSQL no. No es gran problema."*

---

## Ejercicios para Practicar

### Ejercicio 1
Encuentra los valores de `followers` que aparecen exactamente 3 veces.

```sql
SELECT followers, COUNT(*) 
FROM users 
GROUP BY followers 
HAVING COUNT(*) = 3;
```

### Ejercicio 2
Encuentra los países donde el promedio de `following` es mayor a 2,500.

```sql
SELECT country, AVG(following) AS avg_following
FROM users
GROUP BY country
HAVING AVG(following) > 2500;
```

### Ejercicio 3
Encuentra los países con más de 5 usuarios pero menos de 10.

```sql
SELECT country, COUNT(*) AS total
FROM users
GROUP BY country
HAVING COUNT(*) > 5 AND COUNT(*) < 10;
```

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Propósito de HAVING** | Filtrar resultados después de `GROUP BY` |
| **Diferencia clave** | `WHERE` filtra filas; `HAVING` filtra grupos |
| **Posición en el query** | `GROUP BY` → `HAVING` → `ORDER BY` |
| **HAVING con agregadas** | ✅ Sí (`COUNT(*) > 5`) |
| **WHERE con agregadas** | ❌ No (error) |
| **Alias en HAVING** | En PostgreSQL ❌ No funciona |
| **Caso de uso** | "Países con más de X usuarios", "Followers que aparecen más de N veces" |

---

> **Tip Final del DBA Senior:**
>
> La diferencia entre `WHERE` y `HAVING` es un clásico en entrevistas de trabajo para puestos de datos. La respuesta correcta es:
>
> - `WHERE` filtra **filas individuales** antes de agrupar
> - `HAVING` filtra **grupos** después de agrupar
>
> **Un truco que uso:** Si piensas "quiero filtrar por el resultado de un `COUNT`, `SUM`, `AVG`, etc.", automáticamente piensa en `HAVING`.
>
> **Ejemplo del mundo real:**
> ```sql
> -- Encontrar clientes que han hecho más de 10 compras
> SELECT cliente_id, COUNT(*) AS compras
> FROM ventas
> GROUP BY cliente_id
> HAVING COUNT(*) > 10;
> ```
>
> **Próxima clase:** Veremos `DISTINCT` para eliminar duplicados y `IN` para filtrar por múltiples valores.