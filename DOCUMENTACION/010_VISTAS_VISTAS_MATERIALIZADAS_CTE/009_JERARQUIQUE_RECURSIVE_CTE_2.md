# CTE Recursivo para Jerarquías — Obteniendo la Cadena de Mando

**Objetivos:**

- Implementar un CTE recursivo para consultar estructuras jerárquicas
- Comprender cómo funciona la unión de la parte inicial con la parte recursiva
- Aplicar el CTE recursivo para obtener todos los subordinados de un empleado
- Generalizar la consulta para cualquier ID de jefe

---

## El Problema: Encontrar Todos los Subordinados

### Dada la estructura jerárquica

Queremos obtener, para un empleado dado, **todos** sus subordinados (directos e indirectos).

| Si buscamos... | Debe devolver... |
|----------------|------------------|
| Carlos (id=1) | Susana, Juan, Pedro, Melisa, Carmen, Ramiro, Fernando, Eduardo |
| Juan (id=3) | Pedro, Melisa, Ramiro, Fernando, Eduardo |
| Melisa (id=5) | Ramiro, Fernando, Eduardo |
| Susana (id=2) | Carmen |
| Carla (id=10) | (ninguno) |

---

## Estructura del CTE Recursivo para Jerarquías

### Sintaxis general

```sql
WITH RECURSIVE cte_name AS (
    -- Parte inicial: el empleado "raíz" desde donde empezar
    SELECT 
        id, 
        name, 
        reports_to,
        1 AS level  -- nivel de profundidad (opcional)
    FROM employees
    WHERE id = 1  -- ← ID del jefe que queremos
    
    UNION ALL
    
    -- Parte recursiva: encontrar subordinados
    SELECT 
        e.id, 
        e.name, 
        e.reports_to,
        cte.level + 1
    FROM employees e
    INNER JOIN cte_name cte ON e.reports_to = cte.id
)
SELECT * FROM cte_name;
```

---

## Implementación Paso a Paso

### Paso 1: Parte inicial (anchor)

Seleccionamos al empleado raíz (Carlos, id=1)

```sql
SELECT 
    id, 
    name, 
    reports_to,
    1 AS level
FROM employees
WHERE id = 1;  -- Carlos
```

**Resultado inicial:**

| id | name | reports_to | level |
|----|------|------------|-------|
| 1 | Carlos | NULL | 1 |

### Paso 2: Unir con la parte recursiva

```sql
SELECT 
    e.id, 
    e.name, 
    e.reports_to,
    cte.level + 1
FROM employees e
INNER JOIN cte_name cte ON e.reports_to = cte.id
```

**Explicación de la condición `ON e.reports_to = cte.id`:**

| Significado | Explicación |
|-------------|-------------|
| `e.reports_to` | El jefe del empleado actual |
| `cte.id` | El ID del jefe desde la iteración anterior |
| La condición | Encuentra empleados cuyo jefe es el ID que acabamos de procesar |

### Paso 3: CTE recursivo completo

```sql
WITH RECURSIVE bosses AS (
    -- Inicialización: empezar con Carlos
    SELECT 
        id, 
        name, 
        reports_to,
        1 AS level
    FROM employees
    WHERE id = 1  -- ← Cambiar este ID para cualquier jefe
    
    UNION ALL
    
    -- Parte recursiva: encontrar subordinados
    SELECT 
        e.id, 
        e.name, 
        e.reports_to,
        b.level + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
)
SELECT * FROM bosses;
```

---

## Resultados por ID de Jefe

### Ejemplo 1: Subordinados de Carlos (id=1)

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS level
    FROM employees
    WHERE id = 1
    UNION ALL
    SELECT e.id, e.name, e.reports_to, b.level + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
)
SELECT * FROM bosses;
```

**Resultado:**

| id | name | reports_to | level |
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

### Ejemplo 2: Subordinados de Juan (id=3)

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS level
    FROM employees
    WHERE id = 3  -- Juan
    UNION ALL
    SELECT e.id, e.name, e.reports_to, b.level + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
)
SELECT * FROM bosses;
```

**Resultado:**

| id | name | reports_to | level |
|----|------|------------|-------|
| 3 | Juan | 1 | 1 |
| 4 | Pedro | 3 | 2 |
| 5 | Melisa | 3 | 2 |
| 7 | Ramiro | 5 | 3 |
| 8 | Fernando | 7 | 4 |
| 9 | Eduardo | 7 | 4 |

### Ejemplo 3: Subordinados de Melisa (id=5)

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS level
    FROM employees
    WHERE id = 5  -- Melisa
    UNION ALL
    SELECT e.id, e.name, e.reports_to, b.level + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
)
SELECT * FROM bosses;
```

**Resultado:**

| id | name | reports_to | level |
|----|------|------------|-------|
| 5 | Melisa | 3 | 1 |
| 7 | Ramiro | 5 | 2 |
| 8 | Fernando | 7 | 3 |
| 9 | Eduardo | 7 | 3 |

### Ejemplo 4: Subordinados de Carla (id=10)

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS level
    FROM employees
    WHERE id = 10  -- Carla
    UNION ALL
    SELECT e.id, e.name, e.reports_to, b.level + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
)
SELECT * FROM bosses;
```

**Resultado:** Solo Carla (no tiene subordinados)

| id | name | reports_to | level |
|----|------|------------|-------|
| 10 | Carla | NULL | 1 |

---

## Visualización del Flujo Recursivo

### Iteración 1 (inicial)
```
Carlos (id=1, nivel 1)
```

### Iteración 2
```
Buscar empleados con reports_to = 1 → Susana (2), Juan (3)
```

### Iteración 3
```
Buscar empleados con reports_to = 2,3 → Pedro (4), Melisa (5), Carmen (6)
```

### Iteración 4
```
Buscar empleados con reports_to = 4,5,6 → Ramiro (7) (reporta a 5)
```

### Iteración 5
```
Buscar empleados con reports_to = 7 → Fernando (8), Eduardo (9)
```

### Iteración 6
```
Buscar empleados con reports_to = 8,9 → (ninguno, termina)
```

---

## Mejorando la Legibilidad: Ordenar por Nivel

```sql
WITH RECURSIVE bosses AS (
    SELECT id, name, reports_to, 1 AS level
    FROM employees
    WHERE id = 1
    UNION ALL
    SELECT e.id, e.name, e.reports_to, b.level + 1
    FROM employees e
    INNER JOIN bosses b ON e.reports_to = b.id
)
SELECT 
    level,
    id,
    name,
    reports_to
FROM bosses
ORDER BY level, id;
```

---

## Función Reutilizable (Opcional)

### Crear una función que tome cualquier ID

```sql
CREATE OR REPLACE FUNCTION get_subordinates(p_manager_id INTEGER)
RETURNS TABLE(id INTEGER, name VARCHAR, reports_to INTEGER, level INTEGER) AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE subordinates AS (
        SELECT e.id, e.name, e.reports_to, 1 AS level
        FROM employees e
        WHERE e.id = p_manager_id
        
        UNION ALL
        
        SELECT e.id, e.name, e.reports_to, s.level + 1
        FROM employees e
        INNER JOIN subordinates s ON e.reports_to = s.id
    )
    SELECT * FROM subordinates;
END;
$$ LANGUAGE plpgsql;
```

### Usar la función

```sql
-- Subordinados de Juan (id=3)
SELECT * FROM get_subordinates(3);

-- Subordinados de Melisa (id=5)
SELECT * FROM get_subordinates(5);
```

---

## Frases Clave del Instructor

> *"La condición es `ON e.reports_to = b.id`. El boss ID tiene que hacer match con el employee.reports_to, no con el employee.id."*

> *"Eso era para ver si estaban poniendo atención. Ustedes están aprendiendo mucho sobre relacionamiento."*

> *"Este es el objetivo de los CTE recursivos. Es el uso realmente real al cual he llegado a utilizar estos queries recursivos."*

> *"Es mucho más fácil que intentar hacer UNION, UNION, UNION, o crear procedimientos almacenados."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **CTE recursivo** | `WITH RECURSIVE bosses AS (inicial UNION ALL recursivo)` |
| **Parte inicial** | Selecciona el jefe raíz (WHERE id = X) |
| **Parte recursiva** | `INNER JOIN cte ON e.reports_to = cte.id` |
| **Condición clave** | `e.reports_to = cte.id` (encuentra subordinados) |
| **Nivel** | `cte.level + 1` para conocer la profundidad |
| **Caso con Carla** | No tiene subordinados → solo aparece ella |
| **Uso real** | Organigramas, jerarquías, árboles de categorías |

---

> **Tip Final del DBA Senior:**
>
> La clave del CTE recursivo está en entender el `INNER JOIN` de la parte recursiva:
>
> ```sql
> FROM employees e
> INNER JOIN cte_name ON e.reports_to = cte_name.id
> ```
>
> **En español:** "Encuentra todos los empleados cuyo jefe (`reports_to`) es igual a algún ID que ya tenemos en el CTE."
>
> **Ejercicio para practicar:**
> 1. Obtener todos los supervisores de un empleado (subir hacia arriba, no bajar)
> 2. Limitar la recursión a solo 3 niveles de profundidad
> 3. Obtener la cadena de mando completa (ruta) como texto
>
> **Próxima clase:** Resumen de la sección y ejercicios prácticos integradores.