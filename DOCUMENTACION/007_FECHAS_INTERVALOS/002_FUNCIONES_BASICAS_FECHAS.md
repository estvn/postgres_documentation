# Funciones de Fecha en PostgreSQL — NOW, CURRENT_DATE, CURRENT_TIME y DATE_PART

**Objetivos:**

- Utilizar `NOW()`, `CURRENT_DATE` y `CURRENT_TIME` para obtener fechas y horas actuales
- Comprender la diferencia entre fecha del sistema vs fecha de la computadora
- Extraer componentes específicos (horas, minutos, días, meses, años) con `DATE_PART()`
- Aplicar `DATE_PART()` a columnas de fecha (ej. fecha de contratación)
- Consultar documentación oficial para explorar más opciones

---

## Valores Estáticos y Subqueries

### Recordatorio útil

```sql
-- Valores estáticos en SELECT
SELECT 1 AS constante, 1 + 1 AS suma;

-- Subqueries en SELECT
SELECT 
    (SELECT COUNT(*) FROM employees) AS total_empleados,
    (SELECT SUM(salary) FROM employees) AS presupuesto_planilla;
```

> *"Esto es más útil de lo que creen. Podemos usar estas sintaxis para disparar subqueries."*

---

## Funciones de Fecha Actual

### NOW() — Fecha y hora actual completa

```sql
SELECT NOW();
```

**Resultado (ejemplo):** `2024-07-11 14:30:25.123456`

| Componente | Valor |
|------------|-------|
| Año | 2024 |
| Mes | 07 |
| Día | 11 |
| Hora | 14 |
| Minuto | 30 |
| Segundo | 25 |
| Milisegundos | 123456 |

### CURRENT_DATE — Solo la fecha

```sql
SELECT CURRENT_DATE;
```

**Resultado:** `2024-07-11`

### CURRENT_TIME — Solo la hora

```sql
SELECT CURRENT_TIME;
```

**Resultado:** `14:30:25.123456`

### Comparación

```sql
SELECT 
    NOW() AS fecha_hora_completa,
    CURRENT_DATE AS solo_fecha,
    CURRENT_TIME AS solo_hora;
```

| fecha_hora_completa | solo_fecha | solo_hora |
|--------------------|------------|-----------|
| 2024-07-11 14:30:25 | 2024-07-11 | 14:30:25 |

### Dato importante

> *"NOW() me da la fecha, minuto, segundo y milésima de segundo del sistema de la base de datos. No es la fecha de su computadora, es la fecha de la base de datos. Esto es importante porque si el administrador cambia esta fecha, esa es la fecha que ustedes van a obtener."*

---

## DATE_PART() — Extrayendo Componentes de Fecha

### Sintaxis

```sql
DATE_PART('componente', fecha)
```

### Componentes disponibles

| Componente | Descripción | Ejemplo (fecha = 2024-07-11 14:30:25) |
|------------|-------------|----------------------------------------|
| `'year'` | Año | 2024 |
| `'month'` | Mes (1-12) | 7 |
| `'day'` | Día del mes (1-31) | 11 |
| `'hour'` | Hora (0-23) | 14 |
| `'minute'` | Minuto (0-59) | 30 |
| `'second'` | Segundo (0-59) | 25 |
| `'dow'` | Día de la semana (0=domingo) | 4 (jueves) |
| `'doy'` | Día del año (1-366) | 193 |
| `'week'` | Semana del año | 28 |
| `'quarter'` | Trimestre (1-4) | 3 |
| `'decade'` | Década | 202 |
| `'century'` | Siglo | 21 |

### Ejemplo completo

```sql
SELECT 
    NOW() AS fecha_actual,
    DATE_PART('year', NOW()) AS year,
    DATE_PART('month', NOW()) AS month,
    DATE_PART('day', NOW()) AS day,
    DATE_PART('hour', NOW()) AS hour,
    DATE_PART('minute', NOW()) AS minute,
    DATE_PART('second', NOW()) AS second;
```

**Resultado:**

| fecha_actual | year | month | day | hour | minute | second |
|--------------|------|-------|-----|------|--------|--------|
| 2024-07-11 14:30:25 | 2024 | 7 | 11 | 14 | 30 | 25 |

---

## Aplicando DATE_PART a Columnas de Tabla

### Ejemplo con tabla employees

```sql
SELECT 
    name,
    hire_date,
    DATE_PART('year', hire_date) AS año_contratacion,
    DATE_PART('month', hire_date) AS mes_contratacion,
    DATE_PART('day', hire_date) AS dia_contratacion
FROM employees;
```

### Consulta dinámica: empleados contratados en el mes actual

```sql
SELECT * FROM employees 
WHERE DATE_PART('month', hire_date) = DATE_PART('month', CURRENT_DATE)
  AND DATE_PART('year', hire_date) = DATE_PART('year', CURRENT_DATE);
```

---

## EXTRACT vs DATE_PART

### Comparación

| EXTRACT | DATE_PART | Diferencia |
|---------|-----------|------------|
| `EXTRACT(YEAR FROM NOW())` | `DATE_PART('year', NOW())` | Sintaxis |
| Estándar ANSI SQL | PostgreSQL específico | Portabilidad |
| `EXTRACT(MONTH FROM fecha)` | `DATE_PART('month', fecha)` | Mismo resultado |

### Preferencia personal

> *"Me gusta `DATE_PART` porque usa palabras humanas y es bastante obvio. 'Year', 'month', 'day', 'hour', 'minute', 'second'."*

### Versión con EXTRACT (equivalente)

```sql
SELECT 
    EXTRACT(YEAR FROM NOW()) AS year,
    EXTRACT(MONTH FROM NOW()) AS month,
    EXTRACT(DAY FROM NOW()) AS day,
    EXTRACT(HOUR FROM NOW()) AS hour,
    EXTRACT(MINUTE FROM NOW()) AS minute,
    EXTRACT(SECOND FROM NOW()) AS second;
```

---

## Documentación Oficial

### Dónde encontrar más información

> *"En el material adjunto tienen la documentación oficial de PostgreSQL con todas las funciones de extracción de fecha. Ahí pueden ver horas, meses, décadas, 'dow' (día de semana), 'doy' (día del año), 'quarter', 'decade', 'century'."*

### Componentes adicionales útiles

| Componente | Descripción | Ejemplo (2024-07-11) |
|------------|-------------|----------------------|
| `'dow'` | Día de semana (0=domingo) | 4 |
| `'doy'` | Día del año | 193 |
| `'week'` | Número de semana | 28 |
| `'quarter'` | Trimestre | 3 |
| `'decade'` | Década | 202 |
| `'century'` | Siglo | 21 |

---

## Ejemplos Prácticos Combinados

### Ejemplo 1: Edad de empleados (en años)

```sql
SELECT 
    name,
    birth_date,
    DATE_PART('year', AGE(birth_date)) AS edad
FROM employees;
```

### Ejemplo 2: Años de antigüedad

```sql
SELECT 
    name,
    hire_date,
    DATE_PART('year', AGE(hire_date)) AS antiguedad_anios
FROM employees;
```

### Ejemplo 3: Registros del último mes

```sql
SELECT * FROM logs 
WHERE log_date >= NOW() - INTERVAL '30 days';
```

### Ejemplo 4: Cumpleaños de hoy (dinámico)

```sql
SELECT * FROM employees 
WHERE DATE_PART('month', birth_date) = DATE_PART('month', CURRENT_DATE)
  AND DATE_PART('day', birth_date) = DATE_PART('day', CURRENT_DATE);
```

---

## Otras Funciones Útiles del Sistema

```sql
SELECT 
    NOW() AS fecha_hora,
    CURRENT_DATE AS fecha,
    CURRENT_TIME AS hora,
    CURRENT_USER AS usuario_actual,
    VERSION() AS version_postgresql;
```

| fecha_hora | fecha | hora | usuario_actual | version_postgresql |
|------------|-------|------|----------------|-------------------|
| 2024-07-11... | 2024-07-11 | 14:30:25 | alumno | PostgreSQL 15.3 |

---

## Buenas Prácticas

| Práctica | ¿Por qué? |
|----------|-----------|
| **Usar funciones en lugar de literales** | Consultas dinámicas, no requieren actualización anual |
| **Preferir `CURRENT_DATE` sobre `NOW()::DATE`** | Más claro y eficiente |
| **Usar `DATE_PART` o `EXTRACT` según preferencia** | Ambos funcionan, elegir consistencia en el proyecto |
| **Consultar documentación oficial** | Hay muchos componentes disponibles (dow, doy, quarter, etc.) |
| **Probar funciones en SELECT antes de usarlas en WHERE** | Verificar resultado esperado |

---

## Frases Clave del Instructor

> *"NOW() me da la fecha del sistema de la base de datos. No es la fecha de su computadora, es la fecha de la base de datos."*

> *"Estas tres funciones son indispensables para mí: NOW(), CURRENT_DATE, CURRENT_TIME."*

> *"DATE_PART me gusta porque usa palabras humanas: 'year', 'month', 'day', 'hour', 'minute', 'second'."*

> *"En el material adjunto tienen la documentación oficial con todas las funciones de extracción. Ahí pueden ver horas, meses, décadas, 'dow', 'doy', 'quarter'."*

> *"Ojeen primero la documentación oficial, sepan cómo funciona, luego pueden proceder a otras documentaciones."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **NOW()** | Fecha y hora actual del sistema de base de datos |
| **CURRENT_DATE** | Solo fecha actual |
| **CURRENT_TIME** | Solo hora actual |
| **DATE_PART()** | Extrae componentes específicos ('year', 'month', 'day', etc.) |
| **Componentes útiles** | year, month, day, hour, minute, second, dow, doy, week, quarter, decade, century |
| **Diferencia clave** | La fecha es de la base de datos, no de la computadora local |
| **Documentación** | Material adjunto + enlaces a documentación oficial |
| **Próxima clase** | Uso práctico de intervalos y DATE_TRUNC |

---

> **Tip Final del DBA Senior:**
>
> `DATE_PART` y `EXTRACT` son dos caras de la misma moneda. Elige una y sé consistente en tu código.
>
> **Mi preferencia:**
> ```sql
> -- Prefiero EXTRACT por ser estándar ANSI SQL
> SELECT 
>     EXTRACT(YEAR FROM hire_date) AS anno,
>     EXTRACT(MONTH FROM hire_date) AS mes
> FROM employees;
> 
> -- Pero DATE_PART es igual de válido
> SELECT 
>     DATE_PART('year', hire_date) AS anno,
>     DATE_PART('month', hire_date) AS mes
> FROM employees;
> ```
>
> **Componentes útiles que no vimos pero necesitarás:**
> ```sql
> -- Día de la semana (0=domingo, 1=lunes...)
> EXTRACT(DOW FROM fecha) -- o DATE_PART('dow', fecha)
> 
> -- Día del año (1-366)
> EXTRACT(DOY FROM fecha) -- o DATE_PART('doy', fecha)
> 
> -- Semana del año (ISO)
> EXTRACT(WEEK FROM fecha) -- o DATE_PART('week', fecha)
> 
> -- Trimestre
> EXTRACT(QUARTER FROM fecha) -- o DATE_PART('quarter', fecha)
> ```
>
> **Próxima clase:** Intervalos (`INTERVAL`) y `DATE_TRUNC` para cálculos dinámicos como "empleados contratados en los últimos 12 meses".