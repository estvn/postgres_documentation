# Vistas (Views) en PostgreSQL — Creación, Uso y Gestión con DATE_TRUNC

**Objetivos:**

- Utilizar `DATE_TRUNC()` para agrupar datos por año, semana, mes, etc.
- Combinar funciones agregadas con `GROUP BY` en fechas truncadas
- Entender qué son las vistas y cómo simplifican queries complejos
- Diferenciar entre `CREATE VIEW` y `CREATE OR REPLACE VIEW`
- Aprender las limitaciones de las vistas (no almacenan datos, no soportan DROP COLUMN)

---

## DATE_TRUNC() — Truncar Fechas para Agrupación

### El problema

> *"Queremos saber cuántos posts se han hecho por semana. Tenemos la fecha de creación (con hora, minuto, segundo), pero necesitamos agrupar por semana."*

### La solución: DATE_TRUNC

```sql
DATE_TRUNC('unidad', fecha)
```

### Unidades comunes

| Unidad | Resultado (ejemplo con 2024-05-24 14:30:00) |
|--------|---------------------------------------------|
| `'year'` | 2024-01-01 00:00:00 |
| `'month'` | 2024-05-01 00:00:00 |
| `'week'` | 2024-05-20 00:00:00 (inicio de semana ISO) |
| `'day'` | 2024-05-24 00:00:00 |
| `'hour'` | 2024-05-24 14:00:00 |

### Ejemplo básico

```sql
SELECT 
    created_at,
    DATE_TRUNC('year', created_at) AS year_trunc,
    DATE_TRUNC('week', created_at) AS week_trunc
FROM posts
ORDER BY created_at DESC;
```

**Resultado:**

| created_at | year_trunc | week_trunc |
|------------|------------|------------|
| 2024-05-24 14:30:00 | 2024-01-01 | 2024-05-20 |
| 2024-05-23 10:15:00 | 2024-01-01 | 2024-05-20 |
| 2024-05-15 09:00:00 | 2024-01-01 | 2024-05-13 |

---

## Agrupación por Año

### Query de ejemplo

```sql
SELECT 
    DATE_TRUNC('year', created_at) AS year,
    COUNT(*) AS post_count
FROM posts
GROUP BY DATE_TRUNC('year', created_at)
ORDER BY year DESC;
```

**Resultado:**

| year | post_count |
|------|------------|
| 2024-01-01 | 94 |
| 2023-01-01 | 1731 |
| 2022-01-01 | 1500 |

---

## Agrupación por Semana

```sql
SELECT 
    DATE_TRUNC('week', created_at) AS week,
    COUNT(*) AS post_count
FROM posts
GROUP BY DATE_TRUNC('week', created_at)
ORDER BY week DESC;
```

**Resultado:**

| week | post_count |
|------|------------|
| 2024-05-20 | 5 |
| 2024-05-13 | 8 |
| 2024-05-06 | 12 |

---

## Combinando con Otras Tablas (JOIN + DATE_TRUNC)

### Problema: Queremos posts por semana Y total de claps en esa semana

```sql
SELECT 
    DATE_TRUNC('week', p.created_at) AS week,
    COUNT(DISTINCT p.post_id) AS posts_count,
    SUM(c.counter) AS total_claps
FROM posts p
LEFT JOIN claps c ON p.post_id = c.post_id
GROUP BY DATE_TRUNC('week', p.created_at)
ORDER BY week DESC;
```

### ¿Por qué COUNT(DISTINCT)?

> *"Cuando hicimos la relación con claps, aparecían 4 filas por cada post. COUNT(DISTINCT p.post_id) nos da el número real de posts, no el número de claps."*

| Sin DISTINCT | Con DISTINCT |
|--------------|--------------|
| Cuenta cada clap como un post | Cuenta cada post una sola vez |

### Suma de claps

```sql
SUM(c.counter) AS total_claps
```

Esto suma todos los contadores de claps en esa semana.

---

## Vistas (Views) — Simplificando Queries Complejos

### ¿Qué es una vista?

> *"Una vista es como un alias que le podemos poner a un query. Funciona como si fuera una tabla, pero realmente no lo es."*

### Sintaxis básica

```sql
CREATE VIEW nombre_vista AS
SELECT columnas
FROM tablas
WHERE condiciones;
```

### Ejemplo: Crear una vista para posts por semana

```sql
CREATE VIEW posts_per_week AS
SELECT 
    DATE_TRUNC('week', p.created_at) AS week,
    COUNT(DISTINCT p.post_id) AS posts_count,
    SUM(c.counter) AS total_claps
FROM posts p
LEFT JOIN claps c ON p.post_id = c.post_id
GROUP BY DATE_TRUNC('week', p.created_at);
```

### Usar la vista

```sql
-- Consultar la vista como si fuera una tabla
SELECT * FROM posts_per_week ORDER BY week DESC;

-- Filtrar resultados
SELECT * FROM posts_per_week 
WHERE week > '2024-01-01' 
ORDER BY posts_count DESC;
```

---

## CREATE OR REPLACE VIEW — Actualizar Vistas

### ¿Cuándo usar REPLACE?

Cuando necesitas cambiar la definición de una vista existente.

### Sintaxis

```sql
CREATE OR REPLACE VIEW nombre_vista AS
SELECT columnas_modificadas
FROM tablas
WHERE condiciones;
```

### Ejemplo: Añadir columna a la vista

```sql
CREATE OR REPLACE VIEW posts_per_week AS
SELECT 
    DATE_TRUNC('week', p.created_at) AS week,
    COUNT(DISTINCT p.post_id) AS posts_count,
    SUM(c.counter) AS total_claps,
    COUNT(c.counter) AS number_of_claps  -- Nueva columna
FROM posts p
LEFT JOIN claps c ON p.post_id = c.post_id
GROUP BY DATE_TRUNC('week', p.created_at);
```

### Limitaciones de REPLACE VIEW

| Operación | ¿Soportada? |
|-----------|-------------|
| Añadir columna al final | ✅ Sí |
| Cambiar orden de columnas | ❌ No |
| Eliminar columna | ❌ No |
| Renombrar columna | ⚠️ Con `ALTER VIEW` |
| Cambiar tipo de columna | ❌ No (requiere recrear) |

---

## ALTER VIEW — Modificaciones Limitadas

### Operaciones soportadas

```sql
-- Renombrar vista
ALTER VIEW posts_per_week RENAME TO posts_weekly_summary;

-- Renombrar columna de vista
ALTER VIEW posts_per_week RENAME COLUMN posts_count TO total_posts;

-- Cambiar propietario
ALTER VIEW posts_per_week OWNER TO nuevo_propietario;

-- Establecer esquema
ALTER VIEW posts_per_week SET SCHEMA nuevo_esquema;
```

### Lo que NO se puede hacer con ALTER VIEW

| Operación | Alternativa |
|-----------|-------------|
| Eliminar columna | `DROP VIEW` y recrear |
| Cambiar tipo de columna | `DROP VIEW` y recrear |
| Cambiar orden de columnas | `DROP VIEW` y recrear |
| Modificar lógica del query | `CREATE OR REPLACE VIEW` |

---

## DROP VIEW — Eliminar Vistas

### Sintaxis

```sql
DROP VIEW nombre_vista;

-- Eliminar si existe (evita error)
DROP VIEW IF EXISTS nombre_vista;

-- Eliminar en cascada (también elimina objetos dependientes)
DROP VIEW nombre_vista CASCADE;
```

### Ejemplo

```sql
-- Eliminar la vista
DROP VIEW IF EXISTS posts_per_week;

-- Recrear con nueva definición
CREATE VIEW posts_per_week AS
SELECT 
    DATE_TRUNC('week', p.created_at) AS week,
    COUNT(DISTINCT p.post_id) AS posts_count,
    SUM(c.counter) AS total_claps
FROM posts p
LEFT JOIN claps c ON p.post_id = c.post_id
GROUP BY DATE_TRUNC('week', p.created_at);
```

---

## Limitaciones Importantes de las Vistas

### Advertencia del instructor

> *"La vista no almacena datos. Cuando llaman la vista, ejecutan el query subyacente. Si luego hacen agregaciones sobre la vista, es un doble procesamiento: primero la vista, luego su agregación."*

### Ejemplo de ineficiencia

```sql
-- ❌ Ineficiente: la vista hace GROUP BY, luego otro GROUP BY
SELECT week, SUM(posts_count) 
FROM posts_per_week 
GROUP BY week;

-- ✅ Mejor: ir directamente a la fuente
SELECT DATE_TRUNC('week', created_at) AS week, COUNT(*) 
FROM posts 
GROUP BY week;
```

### ¿Cuándo es aceptable usar vistas?

| Situación | ¿Usar vista? |
|-----------|--------------|
| Simplificar queries complejos | ✅ Sí |
| Ahorrar escritura repetitiva | ✅ Sí |
| Datos que se consultan frecuentemente sin cambios | ✅ Sí |
| Consultas que requieren agregaciones adicionales | ⚠️ Cuidado (doble procesamiento) |
| Datos en tiempo real | ✅ Sí (la vista siempre está actualizada) |

---

## Vista vs Subquery vs CTE

| Aspecto | Vista | Subquery | CTE (WITH) |
|---------|-------|----------|------------|
| **Persistencia** | Permanente | Temporal | Temporal |
| **Reutilización** | En múltiples queries | Solo en ese query | Solo en ese query |
| **Rendimiento** | Ejecuta query cada vez | Similar a CTE | Similar a subquery |
| **Legibilidad** | Alta (nombrar lógica) | Baja (anidada) | Alta |
| **Índices** | No aplica | N/A | N/A |

---

## Frases Clave del Instructor

> *"DATE_TRUNC('week', created_at) trunca la fecha y la deja al inicio de la semana. Es muy conveniente para agrupar."*

> *"Cuando hicimos la relación con claps, aparecían 4 filas por cada post. COUNT(DISTINCT p.post_id) nos da el número real de posts."*

> *"Una vista es como un alias que le podemos poner a un query. Funciona como si fuera una tabla."*

> *"La vista no almacena datos. Cuando llaman la vista, ejecutan el query subyacente."*

> *"Si hacen agregaciones sobre una vista, es un doble procesamiento. A veces es mejor ir directamente a las tablas."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **DATE_TRUNC('week')** | Trunca fecha al inicio de la semana |
| **Agrupación por semana** | `GROUP BY DATE_TRUNC('week', created_at)` |
| **COUNT(DISTINCT)** | Evita contar duplicados en JOINs |
| **CREATE VIEW** | Guarda un query como objeto reusable |
| **CREATE OR REPLACE VIEW** | Actualiza definición de vista (limitado) |
| **ALTER VIEW** | Renombrar vistas/columnas |
| **DROP VIEW** | Eliminar vista |
| **Limitación clave** | Las vistas no almacenan datos (ejecutan query cada vez) |

---

> **Tip Final del DBA Senior:**
>
> `DATE_TRUNC` es una de las funciones más útiles para reportes temporales. Combinada con vistas, puede simplificar enormemente el trabajo de analistas.
>
> **Ejemplo de reporte semanal completo:**
> ```sql
> CREATE VIEW weekly_engagement AS
> SELECT 
>     DATE_TRUNC('week', p.created_at) AS week,
>     COUNT(DISTINCT p.author_id) AS active_authors,
>     COUNT(DISTINCT p.post_id) AS total_posts,
>     COUNT(DISTINCT c.user_id) AS users_who_clapped,
>     SUM(c.counter) AS total_claps
> FROM posts p
> LEFT JOIN claps c ON p.post_id = c.post_id
> GROUP BY DATE_TRUNC('week', p.created_at)
> ORDER BY week DESC;
> ```
>
> **Sobre la ineficiencia:** El instructor tiene razón. Las vistas no son mágicas. Si una vista es lenta, revisa si tiene sentido o si deberías usar una vista materializada.
>
> **Cuándo usar vista vs vista materializada:**
> - **Vista normal:** Datos que cambian frecuentemente, necesitas tiempo real
> - **Vista materializada:** Datos históricos, reportes pesados, refresco periódico
>
> **Próxima clase:** Vistas materializadas y CTE (Common Table Expressions).