# CTE Recursivo con Control de Profundidad — Limitando Niveles Jerárquicos

**Objetivos:**

- Añadir una columna de nivel (profundidad) al CTE recursivo
- Limitar la recursión a un número específico de niveles
- Comprender la diferencia entre filtrar dentro del CTE vs fuera de él
- Identificar cuándo es necesario limitar la recursión (rendimiento)
- Aprender a cancelar consultas recursivas problemáticas

---

## La Necesidad de Controlar la Profundidad

### ¿Por qué limitar la recursión?

| Razón | Explicación |
|-------|-------------|
| **Rendimiento** | Empresas grandes (miles de empleados) pueden tener cadenas largas |
| **Relevancia** | Quizás solo interesan los primeros N niveles |
| **Seguridad** | Evitar recursiones infinitas por errores en los datos (ej. ciclos) |
| **Tiempo de respuesta** | Respuesta más rápida para el usuario |

> *"Si ustedes están en una empresa de 5,000 empleados, los queries recursivos funcionan bien. Pero pueden limitar la profundidad si solo necesitan ciertos niveles."*

---

## Añadiendo una Columna de Nivel (Depth/Level)

### Modificación del CTE recursivo

```sql
WITH RECURSIVE bosses AS (
    -- Inicialización: nivel 1
    SELECT 
        id, 
        name, 
        reports_to,
        1 AS depth   -- ← Nueva columna: nivel de profundidad
    FROM employees
    WHERE id = 1  -- Carlos
    
    UNION ALL
    
    -- Parte recursiva: incrementar el nivel
    SELECT 
        e.id, 
        e.name, 
        e.reports_to,
        b.depth + 1   -- ← Incrementar profundidad
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
)
SELECT * FROM bosses;
```

**Resultado con niveles:**

| id | name | reports_to | depth |
|----|------|------------|-------|
| 1 | Carlos | NULL | 1 |
| 2 | Susana | 1 | 2 |
| 3 | Juan | 1 | 2 |
| 4 | Pedro | 3 | 3 |
| 5 | Melisa | 3 | 3 |
| 6 | Carmen | 2 | 3 |
| 7 | Ramiro | 5 | 4 |
| 8 | Fernando | 7 | 5 |
| 9 | Eduardo | 7 | 5 |

---

## Limitando la Profundidad (WHERE en la Parte Recursiva)

### Sintaxis para limitar niveles

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS depth
    FROM employees
    WHERE id = 1
    
    UNION ALL
    
    SELECT e.id, e.name, e.reports_to, b.depth + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
    WHERE b.depth < 2   -- ← Limitar a 2 niveles de profundidad
)
SELECT * FROM bosses;
```

### Explicación de `WHERE b.depth < N`

| Valor de `depth` en `b` | ¿Continúa? |
|-------------------------|------------|
| `depth = 1` | ✅ Sí (1 < 2) → busca nivel 2 |
| `depth = 2` | ❌ No (2 < 2 es falso) → se detiene |
| `depth = 3` | No llega porque ya se detuvo |

> *"Tan pronto esta condición se cumple, no va a seguir trayendo ni procesando más data."*

---

## Ejemplos por Nivel de Profundidad

### Ejemplo 1: Solo 2 niveles (Carlos y subordinados directos)

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS depth
    FROM employees
    WHERE id = 1
    UNION ALL
    SELECT e.id, e.name, e.reports_to, b.depth + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
    WHERE b.depth < 2  -- ← Solo 2 niveles
)
SELECT * FROM bosses;
```

**Resultado:**

| id | name | reports_to | depth |
|----|------|------------|-------|
| 1 | Carlos | NULL | 1 |
| 2 | Susana | 1 | 2 |
| 3 | Juan | 1 | 2 |

### Ejemplo 2: Hasta 3 niveles

```sql
WHERE b.depth < 3
```

**Resultado adicional:** Pedro, Melisa, Carmen (nivel 3)

### Ejemplo 3: Hasta 4 niveles

```sql
WHERE b.depth < 4
```

**Resultado adicional:** Ramiro (nivel 4)

### Ejemplo 4: Hasta 5 niveles

```sql
WHERE b.depth < 5
```

**Resultado adicional:** Fernando, Eduardo (nivel 5)

---

## Regla Importante: Filtrar Dentro del CTE, No Fuera

### ❌ Incorrecto (filtro fuera del CTE)

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS depth
    FROM employees
    WHERE id = 1
    UNION ALL
    SELECT e.id, e.name, e.reports_to, b.depth + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
)
SELECT * FROM bosses WHERE depth <= 2;  -- ❌ Aún procesó toda la jerarquía
```

**Problema:** El CTE recursivo **primero** calcula TODOS los niveles, **luego** filtra. Esto desperdicia recursos.

### ✅ Correcto (filtro dentro del CTE)

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS depth
    FROM employees
    WHERE id = 1
    UNION ALL
    SELECT e.id, e.name, e.reports_to, b.depth + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
    WHERE b.depth < 2  -- ✅ Se detiene antes de procesar niveles profundos
)
SELECT * FROM bosses;
```

**Ventaja:** La recursión se detiene cuando alcanza el límite, sin procesar niveles innecesarios.

> *"Si ustedes quieren limitar la profundidad, es ideal hacerlo en el query recursivo, no afuera. Porque afuera puede ser que ya sea muy tarde."*

---

## Detección de Ciclos (Protección contra Recursión Infinita)

### El problema de los ciclos

Si por error los datos tienen un ciclo (ej. A reporta a B, y B reporta a A), el CTE recursivo nunca terminaría.

```sql
-- Ejemplo de ciclo (¡no hacer!)
-- UPDATE employees SET reports_to = 3 WHERE id = 3;  -- Juan reportaría a Pedro
-- UPDATE employees SET reports_to = 3 WHERE id = 4;  -- Pedro reportaría a Juan
-- Esto crearía un ciclo: 3 → 4 → 3 → 4 ...
```

### Protección con array de IDs visitados (PostgreSQL 14+)

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS depth, ARRAY[id] AS path
    FROM employees
    WHERE id = 1
    
    UNION ALL
    
    SELECT e.id, e.name, e.reports_to, b.depth + 1, b.path || e.id
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
    WHERE NOT e.id = ANY(b.path)  -- ← Evita ciclos
)
SELECT * FROM bosses;
```

---

## Cómo Cancelar un Query Recursivo Problemático

### Si un query recursivo se está ejecutando demasiado tiempo

| Método | En Table Plus / pgAdmin | En psql |
|--------|------------------------|---------|
| **Botón Cancelar** | Click en "Cancel" o "Stop" | `Ctrl+C` |
| **Matar proceso** | Ver procesos activos → Terminar | `SELECT pg_cancel_backend(pid)` |

> *"Si esto está demorando mucho (ej. tabla de multiplicación sin fin), pueden cancelar ahí y matar el proceso."*

### Encontrar y matar proceso

```sql
-- Ver procesos activos
SELECT pid, query, state, query_start 
FROM pg_stat_activity 
WHERE state = 'active';

-- Cancelar query (suave)
SELECT pg_cancel_backend(pid);

-- Terminar conexión (fuerte)
SELECT pg_terminate_backend(pid);
```

---

## Comparativa de Rendimiento

| Profundidad máxima | Sin límite | Con límite depth < 3 |
|--------------------|------------|---------------------|
| Niveles procesados | Todos | Solo 2 |
| Filas en resultado | 10 | 3 |
| Tiempo en jerarquía pequeña | Similar | Similar |
| Tiempo en jerarquía grande (1000 niveles) | Muy lento | Rápido |

---

## Aplicación Práctica: Reportes por Nivel

### Ejemplo: Solo subordinados directos (nivel 2)

```sql
WITH RECURSIVE subordinates AS (
    SELECT id, name, reports_to, 1 AS level
    FROM employees
    WHERE id = 1
    UNION ALL
    SELECT e.id, e.name, e.reports_to, s.level + 1
    FROM employees e
    INNER JOIN subordinates s ON e.reports_to = s.id
    WHERE s.level < 1  -- Solo nivel 2 (depth + 1 = 2)
)
SELECT * FROM subordinates;
```

### Ejemplo: Reporte con sangría por nivel

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS depth, name AS path
    FROM employees
    WHERE id = 1
    UNION ALL
    SELECT e.id, e.name, e.reports_to, b.depth + 1, b.path || ' > ' || e.name
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
    WHERE b.depth < 3
)
SELECT 
    depth,
    REPEAT('  ', depth - 1) || name AS indented_name,
    path
FROM bosses
ORDER BY path;
```

**Resultado:**

| depth | indented_name | path |
|-------|---------------|------|
| 1 | Carlos | Carlos |
| 2 |   Susana | Carlos > Susana |
| 2 |   Juan | Carlos > Juan |
| 3 |     Pedro | Carlos > Juan > Pedro |
| 3 |     Melisa | Carlos > Juan > Melisa |

---

## Frases Clave del Instructor

> *"Ustedes se crean una nueva columna (depth). Esta columna es la que van a usar para hacer sus verificaciones."*

> *"Si quieren limitar la profundidad, es ideal hacerlo en el query recursivo, no afuera. Porque afuera puede ser que ya sea muy tarde."*

> *"Cuando ustedes colocan el WHERE en el query recursivo, no va a seguir trayendo ni procesando más data, tan pronto esta condición se cumpla."*

> *"Si esto está demorando mucho, pueden cancelar y matar el proceso."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Columna depth** | `1 AS depth` en inicialización, `b.depth + 1` en recursivo |
| **Requisito UNION** | Mismo número de columnas en ambas partes |
| **Limitar profundidad** | `WHERE b.depth < N` en parte recursiva |
| **Filtrar dentro** | Mejor rendimiento (detiene recursión temprano) |
| **Filtrar fuera** | ❌ Procesa toda la jerarquía innecesariamente |
| **Cancelar query** | Botón Cancel / `pg_cancel_backend()` |
| **Uso práctico** | Organigramas, reportes por nivel, sangrías |

---

> **Tip Final del DBA Senior:**
>
> Controlar la profundidad de recursión es esencial en entornos productivos. Un CTE recursivo sin límite puede ser peligroso si los datos tienen una jerarquía muy profunda o, peor aún, un ciclo.
>
> **Mi receta para CTE recursivos seguros:**
>
> ```sql
> WITH RECURSIVE safe_hierarchy AS (
>     -- Inicialización
>     SELECT id, name, parent_id, 1 AS depth, ARRAY[id] AS path
>     FROM my_table
>     WHERE id = starting_id
>     
>     UNION ALL
>     
>     -- Recursión con límites
>     SELECT child.id, child.name, child.parent_id, parent.depth + 1, parent.path || child.id
>     FROM my_table child
>     INNER JOIN safe_hierarchy parent ON child.parent_id = parent.id
>     WHERE parent.depth < 10  -- Límite de profundidad
>       AND NOT child.id = ANY(parent.path)  -- Detección de ciclos
> )
> SELECT * FROM safe_hierarchy;
> ```
>
> **Buenas prácticas adicionales:**
> 1. Siempre incluir un límite de profundidad en producción
> 2. Considerar la detección de ciclos si los datos pueden tener inconsistencias
> 3. Monitorear consultas recursivas en producción (`pg_stat_activity`)
> 4. En sistemas grandes, considerar `MATERIALIZED PATH` como alternativa más eficiente para consultas frecuentes
>
> **Próxima clase:** Cierre de la sección y resumen de todos los temas de CTE y vistas.