# CTE Recursivos (WITH RECURSIVE) — Introducción y Conceptos Fundamentales

**Objetivos:**

- Comprender qué es un CTE recursivo y cuándo utilizarlo
- Aprender la sintaxis de `WITH RECURSIVE`
- Diferenciar entre la parte inicial (anchor) y la parte recursiva
- Implementar un ejemplo simple (conteo regresivo) para entender el flujo
- Identificar la necesidad de una condición de parada para evitar recursividad infinita

---

## ¿Qué es un CTE Recursivo?

### Definición

> *"Un CTE recursivo es un CTE que se refiere a sí mismo. Es muy útil cuando tienes una estructura jerárquica (como un organigrama, categorías anidadas, o comentarios con respuestas)."*

### Estructura jerárquica (ejemplo)

```
Carlos (CEO)
  └── Juan (Gerente)
        └── Melisa (Supervisora)
              └── Ramiro (Empleado)
                    └── Fernando (Practicante)
```

> *"Si yo quisiera saber qué personas le responden a Juan, deberían aparecer Melisa, Ramiro, Fernando. Porque todas estas personas son subordinadas de Juan."*

---

## Cuándo Usar CTE Recursivos

| Escenario | Ejemplo |
|-----------|---------|
| **Organigrama** | Todos los empleados que reportan a una persona |
| **Categorías anidadas** | Todas las subcategorías de una categoría |
| **Comentarios** | Todos los comentarios hijos de un comentario |
| **Rutas** | Encontrar caminos en un grafo |
| **Árboles genealógicos** | Ancestros o descendientes de una persona |

---

## Sintaxis de WITH RECURSIVE

### Estructura básica

```sql
WITH RECURSIVE nombre_cte AS (
    -- 1. Parte inicial (anchor): valores iniciales
    SELECT valores_iniciales
    
    UNION ALL  -- o UNION
    
    -- 2. Parte recursiva: se refiere a sí misma
    SELECT expresion_recursiva
    FROM nombre_cte
    WHERE condicion_parada
)
SELECT * FROM nombre_cte;
```

### Componentes

| Componente | Propósito | Ejemplo |
|------------|-----------|---------|
| **Parte inicial (anchor)** | Valores que inician la recursión | `SELECT 5 AS n` |
| **UNION ALL** | Combina resultados (mantiene duplicados) | `UNION ALL` |
| **Parte recursiva** | Se ejecuta repetidamente, usando el resultado anterior | `SELECT n-1 FROM cte WHERE n > 1` |
| **Condición de parada** | Detiene la recursión (en WHERE) | `WHERE n > 1` |

---

## Ejemplo 1: Conteo Regresivo (del instructor)

### Objetivo

Generar una cuenta regresiva de 5 a 1.

### Consulta recursiva

```sql
WITH RECURSIVE countdown AS (
    -- Parte inicial: empezar en 5
    SELECT 5 AS value
    
    UNION ALL
    
    -- Parte recursiva: restar 1 mientras sea mayor que 1
    SELECT value - 1
    FROM countdown
    WHERE value > 1
)
SELECT * FROM countdown;
```

**Resultado:**

| value |
|-------|
| 5 |
| 4 |
| 3 |
| 2 |
| 1 |

### Explicación paso a paso

| Iteración | Lo que ocurre | Valor producido |
|-----------|---------------|-----------------|
| **Inicial** | `SELECT 5` | 5 |
| **Recursión 1** | Toma el 5, resta 1 → 4 (y verifica `4 > 1`) | 4 |
| **Recursión 2** | Toma el 4, resta 1 → 3 (`3 > 1`) | 3 |
| **Recursión 3** | Toma el 3, resta 1 → 2 (`2 > 1`) | 2 |
| **Recursión 4** | Toma el 2, resta 1 → 1 (`1 > 1` es falso, se detiene) | 1 |

---

## Ejemplo 2: Conteo Progresivo (tarea del instructor)

### Tarea

> *"Hagan el procedimiento inverso: de 0 a 10"*

### Solución

```sql
WITH RECURSIVE countup AS (
    -- Parte inicial: empezar en 0
    SELECT 0 AS value
    
    UNION ALL
    
    -- Parte recursiva: sumar 1 mientras sea menor que 10
    SELECT value + 1
    FROM countup
    WHERE value < 10
)
SELECT * FROM countup;
```

**Resultado:**

| value |
|-------|
| 0 |
| 1 |
| 2 |
| 3 |
| 4 |
| 5 |
| 6 |
| 7 |
| 8 |
| 9 |
| 10 |

---

## ¿Qué Pasa Sin Condición de Parada?

```sql
-- ❌ PELIGROSO: recursión infinita
WITH RECURSIVE infinite AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM infinite  -- No hay WHERE
)
SELECT * FROM infinite;
```

**Resultado:** La consulta nunca termina (hasta que PostgreSQL la detiene o se acaba la memoria).

> *"Si no ponemos condición de parada, esto seguiría hasta que se acabe la memoria de su computadora."*

### Límite de recursión en PostgreSQL

```sql
-- Ver el límite actual
SHOW max_stack_depth;

-- PostgreSQL tiene un límite de recursión (por defecto, detiene después de cierto número)
-- También puedes usar:
WITH RECURSIVE cte AS (...)
SELECT * FROM cte
LIMIT 100;  -- Límite de seguridad
```

---

## Ejemplo 3: Generar una Secuencia de Números

### Del 1 al 10

```sql
WITH RECURSIVE numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 10
)
SELECT * FROM numbers;
```

### Del 10 al 1 (pares)

```sql
WITH RECURSIVE even_numbers AS (
    SELECT 10 AS n
    UNION ALL
    SELECT n - 2 FROM even_numbers WHERE n > 2
)
SELECT * FROM even_numbers;
```

**Resultado:** 10, 8, 6, 4, 2

---

## Ejemplo 4: Generar Fechas

### Generar todos los días del mes actual

```sql
WITH RECURSIVE dates AS (
    SELECT DATE_TRUNC('month', CURRENT_DATE) AS date
    UNION ALL
    SELECT date + INTERVAL '1 day'
    FROM dates
    WHERE date < DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month' - INTERVAL '1 day'
)
SELECT * FROM dates;
```

---

## Anatomía de un CTE Recursivo

### Diagrama de flujo

```
Parte Inicial (Anchor)
        │
        ▼
    [Resultado inicial]
        │
        ▼
    UNION ALL
        │
        ▼
Parte Recursiva ←────┐
        │            │
        ▼            │
   [Nuevos resultados] │
        │            │
        ▼            │
   ¿Condición parada? │
        │            │
       Sí ────────────┘ (sigue)
        │
        ▼
      No (termina)
        │
        ▼
   Resultado final
```

---

## Limitaciones y Consideraciones

| Limitación | Explicación |
|------------|-------------|
| **Recursión infinita** | Siempre incluir condición `WHERE` que termine |
| **Rendimiento** | Puede ser lento con muchas iteraciones |
| **Complejidad** | Difícil de depurar en casos complejos |
| **Materialización** | PostgreSQL materializa el CTE recursivo (no se puede `inline`) |

### Buenas prácticas

| Práctica | Explicación |
|----------|-------------|
| **Usar `UNION ALL`** | Más rápido que `UNION` (evita eliminar duplicados) |
| **Incluir `LIMIT` de seguridad** | Por si la condición de parada falla |
| **Probar con datos pequeños** | Antes de ejecutar en producción |
| **Documentar la recursión** | Explicar qué hace cada paso |

---

## Frases Clave del Instructor

> *"CTE recursivos son muy útiles cuando tienes una estructura jerárquica: un jefe, subordinados, sub-subordinados."*

> *"Si no ponemos condición de parada, esto seguiría hasta que se acabe la memoria de su computadora."*

> *"Hay dos formas de hacer el valor inicial: `VALUES (5)` o `SELECT 5`. Cualquiera funciona."*

> *"Este es nuestro primer query recursivo. Sé que tal vez muchos van a decir 'esto no me sirve absolutamente nada', pero ya van a verlo en la práctica."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **CTE recursivo** | `WITH RECURSIVE nombre AS (query_inicial UNION ALL query_recursivo)` |
| **Parte inicial (anchor)** | Define valores de inicio (`SELECT 5`) |
| **Parte recursiva** | Se refiere al CTE mismo (`SELECT value - 1 FROM cte`) |
| **Condición de parada** | En `WHERE` de la parte recursiva (`WHERE value > 1`) |
| **UNION ALL** | Concatena resultados (puede ser `UNION`, pero más lento) |
| **Riesgo** | Recursión infinita (sin condición de parada) |
| **Tarea** | Hacer conteo progresivo (0 a 10) |

---

> **Tip Final del DBA Senior:**
>
> Los CTE recursivos son como aprender a andar en bicicleta: al principio parece complicado, pero una vez que entiendes el flujo, se vuelve natural.
>
> **Mi truco para entender la recursión:**
> 1. **Primero, escribe la parte inicial sola** → ¿Qué devuelve?
> 2. **Luego, escribe la parte recursiva como si fuera una iteración** → ¿Qué hace con un valor?
> 3. **Finalmente, añade la condición de parada** → ¿Cuándo se detiene?
>
> **Ejemplo mental:**
> ```
> Iteración 0: {5}
> Iteración 1: {5} + {5-1=4} = {5,4}
> Iteración 2: {5,4} + {4-1=3} = {5,4,3}
> Iteración 3: {5,4,3} + {3-1=2} = {5,4,3,2}
> Iteración 4: {5,4,3,2} + {2-1=1} = {5,4,3,2,1}
> Iteración 5: 1 > 1? No → para
> ```
>
> **Próxima clase:** Ejercicio práctico con estructura jerárquica real (organigrama de empleados) usando CTE recursivo. Veremos cómo listar todos los subordinados de una persona.