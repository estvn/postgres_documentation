# Operaciones con Fechas — Suma de Días, Meses, Años e INTERVAL

**Objetivos:**

- Sumar días, meses y años a una fecha usando `+` e `INTERVAL`
- Comprender la diferencia entre sumar días vs sumar meses (comportamiento calendario)
- Generar intervalos dinámicos con `MAKE_INTERVAL()`
- Aplicar casteo (`::INTEGER`) para convertir valores dinámicos
- Identificar casos de uso prácticos (suscripciones, vencimientos, aniversarios)

---

## Suma Simple de Días

### La forma más sencilla

```sql
SELECT MAX(hire_date) AS fecha_original,
       MAX(hire_date) + 1 AS mas_1_dia,
       MAX(hire_date) + 5 AS mas_5_dias
FROM employees;
```

**Resultado:**

| fecha_original | mas_1_dia | mas_5_dias |
|----------------|-----------|------------|
| 2000-01-04 | 2000-01-05 | 2000-01-09 |

> *"Sumar un día, le pongo +1, y ahí tengo el día 5."*

---

## Suma de Meses y Años (Problemas con Días)

### El problema de sumar días para obtener un mes

```sql
-- ❌ Esto no es confiable para sumar un mes
SELECT MAX(hire_date) + 30 AS dias_30;  -- 30 días NO es un mes
```

| Problema | Explicación |
|----------|-------------|
| Enero tiene 31 días | Sumar 30 días desde el 4 de enero da 3 de febrero, no 4 de febrero |
| Febrero tiene 28/29 días | Sumar 30 días desde el 4 de febrero da resultados aún más incorrectos |
| Años bisiestos | El número de días por mes varía |

> *"Si una persona se suscribe el 4 de enero, debería terminar el 4 de febrero. Sumar 30 días es volátil y propenso a errores."*

### La solución correcta: `INTERVAL`

```sql
-- ✅ Sumar exactamente 1 mes (comportamiento calendario)
SELECT MAX(hire_date) + INTERVAL '1 month' AS mas_1_mes;
```

**Resultado:** `2000-02-04` (correcto, mismo día del mes siguiente)

---

## INTERVAL — Sumas Calendario Correctas

### Sintaxis básica

```sql
fecha + INTERVAL 'cantidad unidad'
```

### Unidades disponibles

| Unidad (singular) | Unidad (plural) | Ejemplo |
|-------------------|-----------------|---------|
| `'day'` / `'days'` | Día | `+ INTERVAL '1 day'` |
| `'month'` / `'months'` | Mes | `+ INTERVAL '1 month'` |
| `'year'` / `'years'` | Año | `+ INTERVAL '1 year'` |
| `'hour'` / `'hours'` | Hora | `+ INTERVAL '1 hour'` |
| `'minute'` / `'minutes'` | Minuto | `+ INTERVAL '1 minute'` |

### Ejemplos con la fecha `2000-01-04`

```sql
SELECT 
    MAX(hire_date) AS fecha_original,
    MAX(hire_date) + INTERVAL '1 day' AS mas_1_dia,
    MAX(hire_date) + INTERVAL '1 month' AS mas_1_mes,
    MAX(hire_date) + INTERVAL '1 year' AS mas_1_año;
```

**Resultado:**

| fecha_original | mas_1_dia | mas_1_mes | mas_1_año |
|----------------|-----------|-----------|-----------|
| 2000-01-04 | 2000-01-05 | 2000-02-04 | 2001-01-04 |

### Combinar múltiples unidades

```sql
-- Sumar 1 año, 1 mes y 1 día
SELECT MAX(hire_date) + INTERVAL '1 year 1 month 1 day' AS fecha_final;
```

**Resultado:** `2001-02-05`

> *"Prefiero la sintaxis de '1 year 1 month 1 day' porque es más fácil de leer."*

---

## El Problema de los Valores Dinámicos

### ¿Qué pasa si la cantidad a sumar viene de otra columna?

```sql
-- ❌ Esto NO funciona
SELECT hire_date + INTERVAL years_to_add || ' years' FROM employees;
-- ERROR: No se puede concatenar para formar INTERVAL
```

### ¿Por qué no funciona?

> *"La sintaxis para INTERVAL tiene que estar definida literalmente. No podemos concatenar strings para formar el intervalo."*

---

## Solución Dinámica: MAKE_INTERVAL()

### Sintaxis

```sql
MAKE_INTERVAL(years => años, months => meses, days => días, hours => horas, mins => minutos, secs => segundos)
```

### Ejemplo básico

```sql
-- Crear un intervalo de 23 años
SELECT MAKE_INTERVAL(years => 23);
```

**Resultado:** `23 years`

### Sumar dinámicamente a una fecha

```sql
SELECT MAX(hire_date) + MAKE_INTERVAL(years => 23) AS fecha_mas_23_años;
```

### Usando valores de columnas

```sql
-- Suponiendo que tenemos una columna 'years_to_add'
SELECT 
    name,
    hire_date,
    hire_date + MAKE_INTERVAL(years => years_to_add) AS fecha_futura
FROM employees;
```

---

## Casteo de Valores Dinámicos

### Problema: El valor viene como texto

```sql
-- Si 'years_to_add' es TEXT en lugar de INTEGER
SELECT MAKE_INTERVAL(years => years_to_add::INTEGER) AS intervalo;
```

### Ejemplo con valores calculados

```sql
-- Queremos sumar el año actual (dinámico)
SELECT 
    NOW() AS hoy,
    NOW() + MAKE_INTERVAL(years => EXTRACT(YEAR FROM NOW())::INTEGER) AS futuro;
```

**Desglose del casteo:**

| Componente | Valor | Tipo |
|------------|-------|------|
| `EXTRACT(YEAR FROM NOW())` | 2024 | `NUMERIC` |
| `::INTEGER` | 2024 | `INTEGER` (para MAKE_INTERVAL) |

---

## Ejemplos Prácticos con MAKE_INTERVAL

### Ejemplo 1: Actualizar fechas con valores de columnas

```sql
-- Supongamos una tabla subscriptions
SELECT 
    user_id,
    start_date,
    start_date + MAKE_INTERVAL(months => subscription_months) AS end_date
FROM subscriptions;
```

### Ejemplo 2: Dinámico con EXTRACT

```sql
-- Sumar la cantidad de años desde el año 2000
SELECT 
    hire_date,
    hire_date + MAKE_INTERVAL(years => EXTRACT(YEAR FROM hire_date)::INTEGER - 2000) AS ajustado
FROM employees;
```

### Ejemplo 3: Combinación de unidades

```sql
-- Sumar 5 años, 2 meses y 15 días dinámicamente
SELECT 
    hire_date,
    hire_date + MAKE_INTERVAL(years => 5, months => 2, days => 15) AS fecha_final
FROM employees;
```

---

## Comparativa de Métodos

| Método | Ventaja | Desventaja |
|--------|---------|------------|
| `+ 30` | Simple | ❌ No respeta calendario (meses/años) |
| `+ INTERVAL '1 month'` | ✅ Respeta calendario | ❌ Valor fijo (no dinámico) |
| `MAKE_INTERVAL()` | ✅ Dinámico y respeta calendario | Sintaxis más verbosa |

---

## Resumen de Sintaxis

| Operación | Código |
|-----------|--------|
| Sumar días (simple) | `fecha + 5` |
| Sumar días (interval) | `fecha + INTERVAL '5 days'` |
| Sumar meses | `fecha + INTERVAL '3 months'` |
| Sumar años | `fecha + INTERVAL '2 years'` |
| Múltiples unidades | `fecha + INTERVAL '1 year 2 months 5 days'` |
| Intervalo dinámico | `MAKE_INTERVAL(years => 5, months => 2, days => 15)` |
| Casteo para MAKE_INTERVAL | `MAKE_INTERVAL(years => valor::INTEGER)` |

---

## Frases Clave del Instructor

> *"Si una persona se suscribe el 4 de enero, debería terminar el 4 de febrero. Sumar 30 días es volátil y propenso a errores."*

> *"Prefiero la sintaxis de '1 year 1 month 1 day' porque es más fácil de leer."*

> *"No podemos concatenar para formar el intervalo. La sintaxis tiene que estar definida."*

> *"MAKE_INTERVAL nos permite crear intervalos de forma dinámica, con valores de columnas o cálculos."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Sumar días simple** | `fecha + N` |
| **Sumar meses/años correctamente** | `fecha + INTERVAL '1 month'` |
| **Múltiples unidades** | `INTERVAL '1 year 2 months 5 days'` |
| **Problema** | Los valores de INTERVAL son fijos (no dinámicos) |
| **Solución dinámica** | `MAKE_INTERVAL(years => N, months => M, days => D)` |
| **Casteo necesario** | Usar `::INTEGER` si el valor viene como texto |
| **Próxima clase** | `DATE_TRUNC`, `EXTRACT` y funciones adicionales de fechas |

---

> **Tip Final del DBA Senior:**
>
> El manejo de fechas con `INTERVAL` es una de las características más poderosas de PostgreSQL, pero también una de las más malentendidas.
>
> **Diferencia clave entre sumar días y sumar meses:**
> ```sql
> -- Sumar 30 días vs sumar 1 mes (comportamiento diferente)
> SELECT 
>     DATE '2024-01-31' + 30 AS mas_30_dias,      -- 2024-03-01
>     DATE '2024-01-31' + INTERVAL '1 month' AS mas_1_mes;  -- 2024-02-29
> ```
>
> **MAKE_INTERVAL con valores de columna (muy común en producción):**
> ```sql
> -- Actualizar fechas de vencimiento de suscripciones
> UPDATE subscriptions 
> SET end_date = start_date + MAKE_INTERVAL(months => duration_months);
> 
> -- Calcular fecha de jubilación (edad + 65 años)
> SELECT 
>     name, 
>     birth_date,
>     birth_date + MAKE_INTERVAL(years => 65) AS retirement_date
> FROM employees;
> ```
>
> **Próxima clase:** `DATE_TRUNC` para truncar fechas (inicio de mes, inicio de año, etc.) y funciones adicionales como `AGE()` para calcular edades exactas.