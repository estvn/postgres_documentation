# Common Table Expressions (CTE) Múltiples — Composición de Tablas Virtuales

**Objetivos:**

- Aprender a definir múltiples CTE en una misma consulta
- Comprender cómo los CTE independientes pueden combinarse posteriormente
- Utilizar CTE como "bloques de construcción" para consultas complejas
- Preparar el terreno para CTE recursivos (que siguen la misma sintaxis)

---

## Múltiples CTE en una Consulta

### Sintaxis

```sql
WITH
    cte1 AS (
        SELECT ... 
    ),
    cte2 AS (
        SELECT ... 
    ),
    cte3 AS (
        SELECT ... 
    )
SELECT * FROM cte3;
```

### Características

| Característica | Explicación |
|----------------|-------------|
| **Independencia** | Cada CTE es una tabla virtual separada |
| **Orden** | Se definen en orden, pero no dependen entre sí (a menos que quieras) |
| **Reutilización** | Puedes referenciar CTE anteriores en CTE posteriores |
| **Combinación** | Puedes hacer JOINs entre CTE |

---

## Ejemplo Práctico: Dos CTE Independientes

### Escenario

Queremos analizar:
1. Total de claps por post (`claps_per_post`)
2. Posts creados en 2023 (`posts_from_2023`)

### Paso 1: CTE para claps por post

```sql
WITH claps_per_post AS (
    SELECT 
        post_id,
        SUM(counter) AS total_claps
    FROM claps
    GROUP BY post_id
)
SELECT * FROM claps_per_post;
```

**Resultado:** Cada post con la suma de claps recibidos.

### Paso 2: CTE para posts de 2023

```sql
WITH posts_from_2023 AS (
    SELECT 
        post_id,
        title,
        created_at
    FROM posts
    WHERE created_at BETWEEN '2023-01-01' AND '2023-12-31'
)
SELECT * FROM posts_from_2023;
```

**Resultado:** Todos los posts creados en 2023.

---

## Combinando CTE Independientes

### Unir ambos CTE en una sola consulta

```sql
WITH 
    claps_per_post AS (
        SELECT 
            post_id,
            SUM(counter) AS total_claps
        FROM claps
        GROUP BY post_id
    ),
    posts_from_2023 AS (
        SELECT 
            post_id,
            title,
            created_at
        FROM posts
        WHERE created_at BETWEEN '2023-01-01' AND '2023-12-31'
    )
-- Ahora combinamos ambos CTE
SELECT 
    p.post_id,
    p.title,
    p.created_at,
    c.total_claps
FROM posts_from_2023 p
INNER JOIN claps_per_post c ON p.post_id = c.post_id;
```

**Resultado:** Posts de 2023 con sus totales de claps.

---

## CTE con Subconsulta (Alternativa al JOIN)

### Usando EXISTS en lugar de JOIN

```sql
WITH 
    claps_per_post AS (
        SELECT 
            post_id,
            SUM(counter) AS total_claps
        FROM claps
        GROUP BY post_id
    ),
    posts_from_2023 AS (
        SELECT 
            post_id,
            title,
            created_at
        FROM posts
        WHERE created_at BETWEEN '2023-01-01' AND '2023-12-31'
    )
SELECT * 
FROM claps_per_post c
WHERE c.post_id IN (SELECT post_id FROM posts_from_2023);
```

**Resultado:** Claps de posts que fueron creados en 2023.

---

## CTE Dependientes (Referenciando CTE Anteriores)

### Un CTE puede usar otro CTE ya definido

```sql
WITH 
    claps_per_post AS (
        SELECT post_id, SUM(counter) AS total_claps
        FROM claps
        GROUP BY post_id
    ),
    posts_from_2023 AS (
        SELECT post_id, title
        FROM posts
        WHERE created_at BETWEEN '2023-01-01' AND '2023-12-31'
    ),
    -- Este CTE depende de los dos anteriores
    combined_data AS (
        SELECT 
            p.title,
            c.total_claps,
            CASE 
                WHEN c.total_claps > 100 THEN 'Popular'
                WHEN c.total_claps > 50 THEN 'Regular'
                ELSE 'Poco popular'
            END AS popularity
        FROM posts_from_2023 p
        JOIN claps_per_post c ON p.post_id = c.post_id
    )
SELECT * FROM combined_data
ORDER BY total_claps DESC;
```

---

## CTE vs Una Sola Consulta con JOIN

### ¿Por qué usar CTE si se puede hacer con JOIN?

| Aspecto | Una consulta con JOIN | Múltiples CTE |
|---------|----------------------|---------------|
| **Legibilidad** | Baja (todo junto) | Alta (pasos separados) |
| **Mantenibilidad** | Difícil de modificar | Fácil (cambiar un paso) |
| **Depuración** | Ejecutar todo junto | Ejecutar CTE por separado |
| **Reutilización lógica** | No | Sí (dentro de la consulta) |
| **Rendimiento** | Similar | Similar |

### Ejemplo del instructor

> *"Yo esto lo hubiera hecho en una sola consulta con INNER JOIN y listo. Pero quiero que vean CTE porque es importante para los queries recursivos."*

```sql
-- Alternativa sin CTE (igualmente válida)
SELECT 
    p.post_id,
    p.title,
    p.created_at,
    SUM(c.counter) AS total_claps
FROM posts p
LEFT JOIN claps c ON p.post_id = c.post_id
WHERE p.created_at BETWEEN '2023-01-01' AND '2023-12-31'
GROUP BY p.post_id, p.title, p.created_at;
```

---

## CTE para Depuración Paso a Paso

### Ventaja: Puedes probar cada CTE individualmente

```sql
-- Probar solo el CTE 1
WITH claps_per_post AS (
    SELECT post_id, SUM(counter) AS total_claps
    FROM claps
    GROUP BY post_id
)
SELECT * FROM claps_per_post LIMIT 10;

-- Probar solo el CTE 2
WITH posts_from_2023 AS (
    SELECT post_id, title
    FROM posts
    WHERE created_at BETWEEN '2023-01-01' AND '2023-12-31'
)
SELECT * FROM posts_from_2023 LIMIT 10;

-- Luego de verificar, combinar ambos
WITH 
    claps_per_post AS (...),
    posts_from_2023 AS (...)
SELECT ... -- combinación
```

---

## CTE con UNION y Filtros

### Ejemplo: CTE que combina datos de diferentes años

```sql
WITH 
    posts_2023 AS (
        SELECT post_id, title, '2023' AS year FROM posts 
        WHERE created_at BETWEEN '2023-01-01' AND '2023-12-31'
    ),
    posts_2024 AS (
        SELECT post_id, title, '2024' AS year FROM posts 
        WHERE created_at BETWEEN '2024-01-01' AND '2024-12-31'
    ),
    all_recent_posts AS (
        SELECT * FROM posts_2023
        UNION ALL
        SELECT * FROM posts_2024
    )
SELECT year, COUNT(*) AS total_posts
FROM all_recent_posts
GROUP BY year;
```

---

## Limitaciones y Consideraciones

| Limitación | Explicación |
|------------|-------------|
| **Solo dentro de una consulta** | Los CTE no persisten entre consultas |
| **Optimización** | En versiones antiguas de PostgreSQL, los CTE son "optimization fences" (se materializan) |
| **PostgreSQL 12+** | Optimización mejorada, CTE pueden ser inlined si no hay efectos secundarios |

### Nota sobre rendimiento (PostgreSQL 12+)

```sql
-- En PostgreSQL 12+, esto puede ser optimizado como si fuera un solo query
WITH active_users AS (
    SELECT * FROM users WHERE active = true
)
SELECT * FROM active_users WHERE created_at > '2024-01-01';

-- El planificador puede "inline" el CTE, evitando materialización
```

---

## Resumen de Sintaxis Múltiple CTE

```sql
WITH
    nombre_cte1 AS (
        SELECT col1, col2 FROM tabla1 WHERE condicion1
    ),
    nombre_cte2 AS (
        SELECT col3, col4 FROM tabla2 WHERE condicion2
    ),
    nombre_cte3 AS (
        -- Puede usar nombre_cte1 y nombre_cte2
        SELECT * FROM nombre_cte1 JOIN nombre_cte2 ON ...
    )
SELECT * FROM nombre_cte3;
```

---

## Frases Clave del Instructor

> *"CTE nos permite crear diferentes vistas en memoria, o tablas en memoria, todas las que lleguemos a necesitar, con el objetivo de simplificar queries."*

> *"Son totalmente independientes si no están cruzadas entre sí. Es como crear en memoria este cursor o esta tabla."*

> *"Ustedes pueden probar, jugar con esta información. Este es un uso técnico para simplificar queries."*

> *"Esto es importante comprenderlo cuando lleguemos a la parte de queries recursivos, que literalmente se pueden resolver más fácilmente con queries recursivos."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Múltiples CTE** | Separar lógica en pasos independientes |
| **Combinación** | JOIN o subconsultas entre CTE |
| **Independencia** | Cada CTE puede probarse por separado |
| **Dependencia** | Un CTE puede referenciar CTE anteriores |
| **Preparación** | Base para entender CTE recursivos |

---

> **Tip Final del DBA Senior:**
>
> Los CTE múltiples son excelentes para descomponer problemas complejos en pasos manejables.
>
> **Mi estrategia para queries complejos:**
>
> 1. **Escribo los CTE uno por uno**, verificando resultados intermedios
> 2. **Los combino gradualmente**, asegurando que cada paso funciona
> 3. **Refactorizo**, si veo que algún CTE no es necesario, lo elimino
>
> **Ejemplo de desarrollo paso a paso:**
> ```sql
> -- Día 1: Entender claps por post
> WITH claps_summary AS (...)
> SELECT * FROM claps_summary LIMIT 10;
> 
> -- Día 2: Entender posts activos
> WITH active_posts AS (...)
> SELECT * FROM active_posts LIMIT 10;
> 
> -- Día 3: Combinar
> WITH 
>     claps_summary AS (...),
>     active_posts AS (...),
>     combined AS (...)
> SELECT * FROM combined;
> ```
>
> **Próxima clase:** CTE recursivos para consultar estructuras jerárquicas (organigramas, categorías anidadas). La sintaxis es similar, pero con `UNION ALL` y una referencia a sí mismo.