# Sección 13: Vistas, Vistas Materializadas y Common Table Expressions (CTE)

**Objetivos:**

- Comprender qué son las vistas y cuándo usarlas (alias de consultas)
- Diferenciar entre vistas normales y vistas materializadas
- Identificar casos de uso para vistas materializadas (datos históricos, resúmenes)
- Aprender a usar Common Table Expressions (CTE) con `WITH`
- Implementar consultas recursivas para estructuras jerárquicas

---

## Vistas (Views) — Aliases de Consultas

### ¿Qué es una vista?

> *"Una vista es como un alias que le podemos poner a un query. Es como si fuera una tabla: puedes hacer consultas sobre ella, inclusive hacer otras agrupaciones."*

### Sintaxis

```sql
CREATE VIEW nombre_vista AS
SELECT columnas
FROM tablas
WHERE condiciones;
```

### Ejemplo práctico

```sql
-- Vista: países con sus continentes
CREATE VIEW countries_with_continents AS
SELECT 
    c.name AS country_name,
    ct.name AS continent_name,
    c.population
FROM country c
JOIN continent ct ON c.continent = ct.code;

-- Usar la vista como si fuera una tabla
SELECT * FROM countries_with_continents;
SELECT continent_name, SUM(population) 
FROM countries_with_continents 
GROUP BY continent_name;
```

### ¿Cómo funciona una vista?

| Aspecto | Explicación |
|---------|-------------|
| **Almacenamiento** | Solo guarda la definición del query, no los datos |
| **Ejecución** | Cada vez que se consulta, se ejecuta el query subyacente |
| **Actualización** | Refleja datos en tiempo real (siempre actualizada) |

### Limitación

> *"Cuando hacen una vista que hace agrupación, la agrupación se hace cada vez que consultan la vista. Es como hacer un doble procesamiento."*

```sql
-- La vista agrupa
CREATE VIEW country_count_by_continent AS
SELECT continent, COUNT(*) FROM country GROUP BY continent;

-- Al consultar, se ejecuta el GROUP BY nuevamente
SELECT * FROM country_count_by_continent WHERE continent = 'Asia';
```

---

## Vistas Materializadas (Materialized Views)

### ¿Qué es una vista materializada?

> *"La vista materializada es básicamente la misma vista, con la excepción de que los resultados crean una nueva tabla físicamente."*

| Característica | Vista normal | Vista materializada |
|----------------|--------------|---------------------|
| **Almacenamiento** | Solo definición | Datos físicos en disco |
| **Ejecución** | Cada consulta ejecuta el query | Lee los datos almacenados |
| **Actualización** | Siempre actualizada | Requiere `REFRESH` |
| **Rendimiento** | Depende del query | Muy rápido (lectura directa) |

### Sintaxis

```sql
-- Crear vista materializada
CREATE MATERIALIZED VIEW nombre_vista AS
SELECT columnas
FROM tablas
WHERE condiciones;

-- Actualizar datos (refrescar)
REFRESH MATERIALIZED VIEW nombre_vista;

-- Eliminar vista materializada
DROP MATERIALIZED VIEW nombre_vista;
```

### Ejemplo práctico

```sql
-- Vista materializada: resumen de ventas por mes
CREATE MATERIALIZED VIEW monthly_sales_summary AS
SELECT 
    DATE_TRUNC('month', sale_date) AS month,
    SUM(amount) AS total_sales,
    COUNT(*) AS transaction_count
FROM sales
GROUP BY DATE_TRUNC('month', sale_date);

-- Consulta rápida (no recalcula el GROUP BY)
SELECT * FROM monthly_sales_summary WHERE month > '2024-01-01';

-- Para actualizar (ejecutar periódicamente)
REFRESH MATERIALIZED VIEW monthly_sales_summary;
```

### ¿Cuándo usar vista materializada?

| Situación | ¿Usar? | Razón |
|-----------|--------|-------|
| Datos que no cambian frecuentemente | ✅ Sí | Refresco poco frecuente |
| Resúmenes históricos (ej. ventas 2023) | ✅ Sí | No cambiarán |
| Datos en tiempo real | ❌ No | Estarán desactualizados |
| Consultas muy pesadas y frecuentes | ✅ Sí | Ahorra cómputo |

### Advertencia importante

> *"Una vez construyen la vista materializada, los datos se consideran obsoletos si hay modificaciones justo después. La vista materializada está desactualizada hasta que la refresquen."*

---

## Common Table Expressions (CTE) — WITH

### ¿Qué es un CTE?

> *"Un CTE es como crear una vista pero en memoria. Creas el resultado de un query y puedes hacer solicitudes sobre ese resultado. Es como un subquery, pero más legible."*

### Sintaxis básica

```sql
WITH nombre_cte AS (
    SELECT columnas FROM tablas WHERE condiciones
)
SELECT * FROM nombre_cte;
```

### Ejemplo práctico

```sql
-- CTE: países con alta población
WITH high_population_countries AS (
    SELECT name, population, continent
    FROM country
    WHERE population > 50000000
)
SELECT continent, COUNT(*) AS total, AVG(population) AS avg_pop
FROM high_population_countries
GROUP BY continent;
```

### Múltiples CTEs

```sql
WITH 
    asian_countries AS (
        SELECT code, name FROM country WHERE continent = 3
    ),
    asian_cities AS (
        SELECT c.name AS city_name, ac.name AS country_name
        FROM city c
        JOIN asian_countries ac ON c.countrycode = ac.code
    )
SELECT * FROM asian_cities ORDER BY country_name;
```

### Ventajas de CTE sobre subqueries

| Ventaja | Explicación |
|---------|-------------|
| **Legibilidad** | Consultas más fáciles de leer y mantener |
| **Reutilización** | Mismo CTE usado múltiples veces |
| **Modularidad** | Descomponer problemas complejos en pasos |

---

## CTE Recursivos — Consultas Jerárquicas

### ¿Cuándo se necesita recursividad?

> *"Cuando tienen una estructura jerárquica en sus datos. Por ejemplo: presidente → vicepresidente → gerentes → empleados. Una persona depende de otra, que depende de otra."*

### Estructura típica (tabla auto-referenciada)

```sql
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    manager_id INTEGER REFERENCES employees(id) -- NULL para el jefe máximo
);
```

### Datos de ejemplo

| id | name | manager_id |
|----|------|------------|
| 1 | CEO | NULL |
| 2 | VP Ventas | 1 |
| 3 | VP Tecnología | 1 |
| 4 | Gerente Ventas | 2 |
| 5 | Vendedor | 4 |

### CTE Recursivo — Sintaxis

```sql
WITH RECURSIVE nombre_cte AS (
    -- Parte ancla (condición de parada)
    SELECT columnas FROM tabla WHERE condicion_inicial
    
    UNION ALL
    
    -- Parte recursiva (se une a sí misma)
    SELECT columnas FROM tabla
    JOIN nombre_cte ON condicion_recursiva
)
SELECT * FROM nombre_cte;
```

### Ejemplo: Todos los subordinados de un gerente

```sql
WITH RECURSIVE employee_hierarchy AS (
    -- Parte ancla: empezar por un empleado específico
    SELECT id, name, manager_id, 1 AS level
    FROM employees
    WHERE id = 2  -- VP Ventas
    
    UNION ALL
    
    -- Parte recursiva: encontrar subordinados
    SELECT e.id, e.name, e.manager_id, eh.level + 1
    FROM employees e
    JOIN employee_hierarchy eh ON e.manager_id = eh.id
)
SELECT * FROM employee_hierarchy ORDER BY level, name;
```

**Resultado:**

| id | name | manager_id | level |
|----|------|------------|-------|
| 2 | VP Ventas | 1 | 1 |
| 4 | Gerente Ventas | 2 | 2 |
| 5 | Vendedor | 4 | 3 |

### Ejemplo: Cadena de mando hacia arriba (desde un empleado hasta CEO)

```sql
WITH RECURSIVE chain_of_command AS (
    -- Parte ancla: empleado específico
    SELECT id, name, manager_id, 1 AS level, name AS path
    FROM employees
    WHERE id = 5  -- Vendedor
    
    UNION ALL
    
    -- Parte recursiva: subir al manager
    SELECT e.id, e.name, e.manager_id, coc.level + 1, coc.path || ' -> ' || e.name
    FROM employees e
    JOIN chain_of_command coc ON e.id = coc.manager_id
)
SELECT * FROM chain_of_command ORDER BY level;
```

**Resultado:**

| id | name | manager_id | level | path |
|----|------|------------|-------|------|
| 5 | Vendedor | 4 | 1 | Vendedor |
| 4 | Gerente Ventas | 2 | 2 | Vendedor -> Gerente Ventas |
| 2 | VP Ventas | 1 | 3 | Vendedor -> Gerente Ventas -> VP Ventas |
| 1 | CEO | NULL | 4 | Vendedor -> Gerente Ventas -> VP Ventas -> CEO |

---

## Prevención de Recursividad Infinita

### El problema

> *"Si no definen bien la condición de parada, pueden caer en recursividad infinita (o hasta que PostgreSQL decida detenerse)."*

### Buenas prácticas

| Práctica | Explicación |
|----------|-------------|
| **Siempre usar `UNION ALL`** | `UNION` es más lento y puede causar problemas |
| **Limitar niveles** | Agregar `WHERE level < 10` |
| **Verificar datos** | Asegurar que no haya ciclos en la jerarquía |
| **Probar con datos pequeños** | Antes de ejecutar en producción |

### Prevenir ciclos (PostgreSQL 14+)

```sql
WITH RECURSIVE hierarchy AS (
    SELECT id, name, manager_id, ARRAY[id] AS path
    FROM employees WHERE id = 1
    
    UNION ALL
    
    SELECT e.id, e.name, e.manager_id, h.path || e.id
    FROM employees e
    JOIN hierarchy h ON e.manager_id = h.id
    WHERE NOT e.id = ANY(h.path)  -- ← Evita ciclos
)
SELECT * FROM hierarchy;
```

---

## Comparativa de Técnicas

| Técnica | Almacenamiento | Actualización | Rendimiento | Caso de uso |
|---------|----------------|---------------|-------------|-------------|
| **Vista** | Definición | Tiempo real | Ejecuta query | Simplificar queries complejos |
| **Vista materializada** | Datos físicos | Manual (REFRESH) | Lectura rápida | Resúmenes históricos, reportes |
| **CTE** | En memoria (duración query) | N/A | Similar a subquery | Modularidad, recursividad |
| **CTE recursivo** | En memoria | N/A | Puede ser lento | Estructuras jerárquicas |

---

## Cuándo Usar Cada Uno

| Necesidad | Solución |
|-----------|----------|
| Simplificar un query que usas frecuentemente | **Vista** |
| Reporte de ventas mensual (datos históricos) | **Vista materializada** |
| Descomponer query complejo en pasos lógicos | **CTE** |
| Estructura organizacional (quién reporta a quién) | **CTE recursivo** |
| Árbol de categorías con subcategorías | **CTE recursivo** |
| Datos en tiempo real que requieren JOINs complejos | **Vista** o **CTE** |

---

## Frases Clave del Instructor

> *"Una vista es como un alias que le podemos poner a un query. Es como si fuera una tabla."*

> *"La vista materializada crea una nueva tabla físicamente. Los datos no están actualizados al 100% una vez la construyen."*

> *"La vista materializada es útil porque una vez se construye, no vuelve a ejecutar el query para procesar la información."*

> *"El principal objetivo por el cual he usado CTE es para consultas recursivas, cuando tienen estructuras jerárquicas."*

> *"Si no definen bien la condición de parada, pueden caer en recursividad infinita."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Vista** | Alias de query (no almacena datos) |
| **Vista materializada** | Almacena datos físicamente (requiere REFRESH) |
| **CTE (WITH)** | Query temporal dentro de otro query |
| **CTE recursivo** | `WITH RECURSIVE` para jerarquías |
| **Caso recursivo** | Org chart, categorías, árboles |
| **Prevención** | Evitar ciclos, limitar niveles |

---

> **Tip Final del DBA Senior:**
>
> Las vistas y CTE son herramientas complementarias, no sustitutas.
>
> **Mi estrategia de uso:**
>
> | Herramienta | Cuándo la uso |
> |-------------|---------------|
> | **Vista** | Para simplificar acceso a datos complejos que siempre necesitan JOINs |
> | **Vista materializada** | Para reportes de datos históricos (ej. ventas 2023) |
> | **CTE** | Para queries complejos que no justifican una vista permanente |
> | **CTE recursivo** | Para jerarquías (org chart, árbol de categorías) |
>
> **Ejemplo del mundo real con CTE recursivo:**
> ```sql
> -- Encontrar todos los comentarios hijos de un comentario específico
> WITH RECURSIVE comment_tree AS (
>     SELECT id, parent_id, content, 1 AS depth
>     FROM comments WHERE id = 123
>     
>     UNION ALL
>     
>     SELECT c.id, c.parent_id, c.content, ct.depth + 1
>     FROM comments c
>     JOIN comment_tree ct ON c.parent_id = ct.id
>     WHERE ct.depth < 10  -- Limitar profundidad
> )
> SELECT * FROM comment_tree ORDER BY depth, id;
> ```
>
> **Próxima clase:** Ejercicios prácticos con vistas, CTE y consultas recursivas.