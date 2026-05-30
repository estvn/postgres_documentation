# Manejo de Fechas en PostgreSQL — Extracción, Intervalos y Funciones Dinámicas

**Objetivos:**

- Comprender la importancia del manejo de fechas en bases de datos
- Aprender a extraer componentes de una fecha (año, mes, día, hora, etc.)
- Utilizar funciones de fecha como `NOW()`, `CURRENT_DATE`, `EXTRACT()`, `DATE_PART()`
- Trabajar con intervalos para cálculos dinámicos
- Aplicar fechas en consultas dinámicas (ej. "empleados contratados este año")

---

## ¿Por qué es Importante el Manejo de Fechas?

### Datos que cambian vs datos que no cambian

| Tipo de dato | Ejemplo | ¿Cambia? |
|--------------|---------|----------|
| **Estático** | Fecha de nacimiento | ❌ No cambia |
| **Dinámico** | Edad de una persona | ✅ Cambia con el tiempo |
| **Contextual** | "Empleados contratados este año" | ✅ Depende de la fecha actual |

> *"Usualmente grabamos la fecha de nacimiento que no cambia. Basado en la fecha de nacimiento podemos saber la edad en años, días, horas."*

### El problema de los valores "duros"

```sql
-- ❌ Mal: valor "duro" (hardcoded)
SELECT * FROM employees WHERE hire_date BETWEEN '2024-01-01' AND '2024-12-31';

-- ✅ Bien: dinámico
SELECT * FROM employees WHERE EXTRACT(YEAR FROM hire_date) = EXTRACT(YEAR FROM CURRENT_DATE);
```

> *"No vamos a poner '2023' en duro. Queremos que sea dinámico."*

---

## Tipos de Datos de Fecha/Hora en PostgreSQL

| Tipo de dato | Descripción | Ejemplo |
|--------------|-------------|---------|
| `DATE` | Solo fecha (año-mes-día) | `2024-01-15` |
| `TIME` | Solo hora (sin fecha) | `14:30:00` |
| `TIMESTAMP` | Fecha + hora | `2024-01-15 14:30:00` |
| `TIMESTAMPTZ` | Fecha + hora con zona horaria | `2024-01-15 14:30:00-03` |
| `INTERVAL` | Diferencia entre fechas | `1 year 2 months` |

---

## Funciones de Fecha Actual

### Funciones principales

| Función | Resultado | Descripción |
|---------|-----------|-------------|
| `CURRENT_DATE` | `2024-01-15` | Fecha actual (sin hora) |
| `CURRENT_TIME` | `14:30:00` | Hora actual (sin fecha) |
| `CURRENT_TIMESTAMP` | `2024-01-15 14:30:00` | Fecha y hora actual |
| `NOW()` | `2024-01-15 14:30:00` | Fecha y hora actual (similar a CURRENT_TIMESTAMP) |
| `LOCALTIMESTAMP` | `2024-01-15 14:30:00` | Fecha y hora local (sin zona horaria) |

### Ejemplos

```sql
SELECT 
    CURRENT_DATE AS hoy,
    CURRENT_TIME AS hora_actual,
    NOW() AS ahora,
    NOW()::DATE AS solo_fecha;
```

---

## Extracción de Componentes de Fecha — EXTRACT()

### Sintaxis

```sql
EXTRACT(campo FROM fecha)
```

### Campos disponibles

| Campo | Descripción | Ejemplo (fecha = 2024-01-15) |
|-------|-------------|-------------------------------|
| `YEAR` | Año | 2024 |
| `MONTH` | Mes (1-12) | 1 |
| `DAY` | Día del mes (1-31) | 15 |
| `HOUR` | Hora (0-23) | 14 |
| `MINUTE` | Minuto (0-59) | 30 |
| `SECOND` | Segundo (0-59) | 0 |
| `DOW` | Día de la semana (0=domingo, 1=lunes...) | 2 (martes) |
| `DOY` | Día del año (1-366) | 15 |
| `WEEK` | Semana del año | 3 |
| `QUARTER` | Trimestre (1-4) | 1 |

### Ejemplos prácticos

```sql
SELECT 
    hiredate,
    EXTRACT(YEAR FROM hiredate) AS año_contratacion,
    EXTRACT(MONTH FROM hiredate) AS mes,
    EXTRACT(DAY FROM hiredate) AS dia,
    EXTRACT(DOW FROM hiredate) AS dia_semana
FROM employees;
```

---

## DATE_PART() — Alternativa a EXTRACT()

### Sintaxis

```sql
DATE_PART('campo', fecha)
```

### Ejemplo

```sql
SELECT 
    DATE_PART('year', hiredate) AS año,
    DATE_PART('month', hiredate) AS mes,
    DATE_PART('day', hiredate) AS dia
FROM employees;
```

### EXTRACT() vs DATE_PART()

| EXTRACT | DATE_PART | Diferencia |
|---------|-----------|------------|
| `EXTRACT(YEAR FROM fecha)` | `DATE_PART('year', fecha)` | Preferencia de estilo |
| Estándar SQL | PostgreSQL específico | `EXTRACT` es más portable |

> **Recomendación:** `EXTRACT` es estándar ANSI SQL, funciona en más motores.

---

## Funciones de Formateo — TO_CHAR()

### Sintaxis

```sql
TO_CHAR(fecha, 'formato')
```

### Formatos comunes

| Formato | Descripción | Ejemplo |
|---------|-------------|---------|
| `YYYY` | Año 4 dígitos | 2024 |
| `YY` | Año 2 dígitos | 24 |
| `MM` | Mes (01-12) | 01 |
| `MON` | Nombre corto del mes | Jan |
| `MONTH` | Nombre completo del mes | January |
| `DD` | Día del mes (01-31) | 15 |
| `DY` | Nombre corto del día | Mon |
| `DAY` | Nombre completo del día | Monday |
| `HH24` | Hora formato 24h | 14 |
| `MI` | Minutos | 30 |
| `SS` | Segundos | 00 |

### Ejemplos

```sql
SELECT 
    NOW() AS ahora,
    TO_CHAR(NOW(), 'YYYY-MM-DD') AS fecha_iso,
    TO_CHAR(NOW(), 'DD/MM/YYYY') AS fecha_es,
    TO_CHAR(NOW(), 'Day, DD de Month de YYYY') AS fecha_literal,
    TO_CHAR(NOW(), 'HH24:MI:SS') AS hora;
```

**Resultado:**

| ahora | fecha_iso | fecha_es | fecha_literal | hora |
|-------|-----------|----------|---------------|------|
| 2024-01-15 14:30:00 | 2024-01-15 | 15/01/2024 | Tuesday, 15 of January of 2024 | 14:30:00 |

---

## Cálculos con Fechas: Edad (AGE)

### Función AGE()

```sql
AGE(fecha_nacimiento)
AGE(fecha_inicio, fecha_fin)
```

### Ejemplos

```sql
-- Edad a partir de fecha de nacimiento
SELECT 
    name,
    birth_date,
    AGE(birth_date) AS edad_completa,
    EXTRACT(YEAR FROM AGE(birth_date)) AS edad_anios
FROM employees;

-- Diferencia entre dos fechas
SELECT 
    start_date,
    end_date,
    AGE(end_date, start_date) AS duracion
FROM contracts;
```

### AGE() vs resta directa

```sql
-- AGE() devuelve INTERVAL formateado ('1 year 2 months')
SELECT AGE('2024-03-15', '2023-01-15'); -- Resultado: 1 year 2 months

-- Resta directa devuelve días
SELECT '2024-03-15'::DATE - '2023-01-15'::DATE; -- Resultado: 425 días
```

---

## INTERVAL: Trabajando con Intervalos de Tiempo

### ¿Qué es INTERVAL?

Un intervalo representa una duración de tiempo.

```sql
-- Sintaxis de interval
INTERVAL '1 year'
INTERVAL '2 months'
INTERVAL '30 days'
INTERVAL '1 year 2 months 15 days'
```

### Sumar/Restar intervalos

```sql
-- Fechas futuras/pasadas
SELECT 
    NOW() AS ahora,
    NOW() + INTERVAL '1 year' AS en_un_año,
    NOW() - INTERVAL '30 days' AS hace_30_dias,
    NOW() + INTERVAL '2 months 15 days' AS en_dos_meses_y_medio;
```

### Consultas dinámicas con INTERVAL

```sql
-- Empleados contratados en el último año
SELECT * FROM employees 
WHERE hire_date >= NOW() - INTERVAL '1 year';

-- Próximos cumpleaños (en los próximos 30 días)
SELECT * FROM employees 
WHERE birth_date BETWEEN NOW() AND NOW() + INTERVAL '30 days';

-- Sesiones activas en la última hora
SELECT * FROM user_sessions 
WHERE last_active >= NOW() - INTERVAL '1 hour';
```

---

## Consultas Dinámicas Comunes con Fechas

### Ejemplo 1: Empleados contratados este año

```sql
-- Método 1: EXTRACT (dinámico)
SELECT * FROM employees 
WHERE EXTRACT(YEAR FROM hire_date) = EXTRACT(YEAR FROM CURRENT_DATE);

-- Método 2: Rango dinámico
SELECT * FROM employees 
WHERE hire_date >= DATE_TRUNC('year', CURRENT_DATE);
```

### Ejemplo 2: Empleados contratados en el mes actual

```sql
SELECT * FROM employees 
WHERE EXTRACT(YEAR FROM hire_date) = EXTRACT(YEAR FROM CURRENT_DATE)
  AND EXTRACT(MONTH FROM hire_date) = EXTRACT(MONTH FROM CURRENT_DATE);
```

### Ejemplo 3: Próximos vencimientos (7 días)

```sql
SELECT * FROM contracts 
WHERE expiry_date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '7 days'
ORDER BY expiry_date;
```

### Ejemplo 4: Registros del último trimestre

```sql
SELECT * FROM sales 
WHERE sale_date >= DATE_TRUNC('quarter', CURRENT_DATE);
```

---

## DATE_TRUNC() — Truncar Fechas

### Sintaxis

```sql
DATE_TRUNC('unidad', fecha)
```

### Unidades disponibles

| Unidad | Resultado (ej. 2024-01-15 14:30:00) |
|--------|--------------------------------------|
| `'year'` | 2024-01-01 00:00:00 |
| `'quarter'` | 2024-01-01 00:00:00 (Q1) |
| `'month'` | 2024-01-01 00:00:00 |
| `'week'` | 2024-01-15 00:00:00 (inicio de semana) |
| `'day'` | 2024-01-15 00:00:00 |
| `'hour'` | 2024-01-15 14:00:00 |

### Ejemplos

```sql
-- Inicio del año actual
SELECT DATE_TRUNC('year', CURRENT_DATE);

-- Ventas del mes actual
SELECT * FROM sales 
WHERE sale_date >= DATE_TRUNC('month', CURRENT_DATE);

-- Usuarios registrados esta semana
SELECT * FROM users 
WHERE created_at >= DATE_TRUNC('week', CURRENT_DATE);
```

---

## Funciones Adicionales de Fechas

| Función | Descripción | Ejemplo |
|---------|-------------|---------|
| `DATE_TRUNC()` | Trunca fecha a unidad especificada | `DATE_TRUNC('month', NOW())` |
| `EXTRACT()` | Extrae componente | `EXTRACT(YEAR FROM NOW())` |
| `AGE()` | Diferencia entre fechas | `AGE(birth_date)` |
| `TO_CHAR()` | Formatea fecha como texto | `TO_CHAR(NOW(), 'YYYY-MM-DD')` |
| `MAKE_DATE()` | Construye fecha desde componentes | `MAKE_DATE(2024, 1, 15)` |
| `JUSTIFY_DAYS()` | Normaliza intervalos | `JUSTIFY_DAYS(INTERVAL '35 days')` → `1 month 5 days` |

---

## Buenas Prácticas con Fechas

| Práctica | ¿Por qué? |
|----------|-----------|
| **Usar funciones en lugar de literales** | Dinámico, no hay que actualizar queries cada año |
| **Preferir `EXTRACT` sobre `DATE_PART`** | Estándar ANSI SQL (portable) |
| **Usar `CURRENT_DATE` en lugar de `NOW()::DATE`** | Más claro y eficiente |
| **Evitar funciones en columnas en `WHERE`** | Puede impedir el uso de índices |
| **Indexar columnas de fecha** | Si se consulta frecuentemente |

### Ejemplo de problema con índices

```sql
-- ❌ Puede no usar índice en hire_date
SELECT * FROM employees WHERE EXTRACT(YEAR FROM hire_date) = 2024;

-- ✅ Puede usar índice en hire_date
SELECT * FROM employees WHERE hire_date >= '2024-01-01' AND hire_date < '2025-01-01';
```

---

## Resumen de Funciones de Fecha

| Función | Propósito | Ejemplo |
|---------|-----------|---------|
| `CURRENT_DATE` | Fecha actual | `CURRENT_DATE` |
| `NOW()` | Fecha y hora actual | `NOW()` |
| `EXTRACT()` | Extraer componente | `EXTRACT(YEAR FROM fecha)` |
| `DATE_PART()` | Extraer componente (PG specific) | `DATE_PART('year', fecha)` |
| `TO_CHAR()` | Formatear fecha | `TO_CHAR(fecha, 'YYYY-MM-DD')` |
| `AGE()` | Diferencia entre fechas | `AGE(birth_date)` |
| `DATE_TRUNC()` | Truncar fecha | `DATE_TRUNC('month', fecha)` |
| `INTERVAL` | Duración de tiempo | `fecha + INTERVAL '1 year'` |

---

## Frases Clave del Instructor

> *"Usualmente grabamos la fecha de nacimiento que no cambia. Basado en eso podemos saber la edad en años, días, horas."*

> *"No vamos a poner '2023' en duro. Queremos que sea dinámico."*

> *"Necesitamos saber la fecha actual, cómo extraer parte de la fecha, el año, el día, los segundos."*

> *"Vamos a aprender cómo hacer intervalos para que nuestro código sea dinámico."*

> *"No es una sección muy larga, tiene sus tareas, y nos vemos en la próxima clase."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Tipos de fecha** | DATE, TIME, TIMESTAMP, TIMESTAMPTZ, INTERVAL |
| **Fecha actual** | `CURRENT_DATE`, `CURRENT_TIMESTAMP`, `NOW()` |
| **Extraer componentes** | `EXTRACT(YEAR FROM fecha)`, `DATE_PART()` |
| **Formatear** | `TO_CHAR(fecha, 'YYYY-MM-DD')` |
| **Diferencias** | `AGE(fecha1, fecha2)`, resta directa (`días`) |
| **Intervalos** | `fecha + INTERVAL '1 year'` |
| **Truncar** | `DATE_TRUNC('month', fecha)` |
| **Buenas prácticas** | Usar funciones dinámicas, evitar funciones en WHERE para índices |

---

> **Tip Final del DBA Senior:**
>
> El manejo de fechas es uno de los aspectos más importantes en bases de datos del mundo real. Aquí mis reglas de oro:
>
> **1. Siempre usa tipos de fecha nativos**
> ```sql
> -- ❌ No guardes fechas como texto
> CREATE TABLE mal (fecha_nacimiento VARCHAR(10));
> 
> -- ✅ Usa DATE
> CREATE TABLE bien (fecha_nacimiento DATE);
> ```
>
> **2. Para cálculos dinámicos, usa funciones**
> ```sql
> -- Empleados que cumplen años hoy (sin hardcodear)
> SELECT * FROM employees 
> WHERE EXTRACT(MONTH FROM birth_date) = EXTRACT(MONTH FROM CURRENT_DATE)
>   AND EXTRACT(DAY FROM birth_date) = EXTRACT(DAY FROM CURRENT_DATE);
> ```
>
> **3. INTERVAL es tu amigo para ventanas de tiempo**
> ```sql
> -- Últimos 7 días (rolling window)
> SELECT * FROM logs WHERE created_at >= NOW() - INTERVAL '7 days';
> ```
>
> **4. Cuidado con la zona horaria**
> ```sql
> -- En producción con usuarios globales, usa TIMESTAMPTZ
> CREATE TABLE events (event_time TIMESTAMPTZ DEFAULT NOW());
> ```
>
> **5. Indexa fechas para consultas de rango**
> ```sql
> CREATE INDEX idx_employees_hiredate ON employees (hire_date);
> ```
>
> **Próxima clase:** Ejercicios prácticos con fechas: calcular edades, filtrar por rangos dinámicos y crear reportes temporales.