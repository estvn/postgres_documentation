# Diferencia entre Fechas — AGE, INTERVAL y Actualizaciones Dinámicas

**Objetivos:**

- Calcular la diferencia entre dos fechas (días, meses, años)
- Usar `AGE()` para obtener intervalos legibles (`X years X months X days`)
- Extraer componentes específicos con `EXTRACT` o `DATE_PART`
- Implementar actualizaciones masivas de fechas usando `INTERVAL`
- Aplicar la regla de oro: verificar con `SELECT` antes de ejecutar `UPDATE`

---

## El Problema: Calcular Años de Antigüedad

### Pregunta de negocio

> *"¿Cuántos años lleva un empleado en la empresa?"*

### Fórmula conceptual

```sql
Años_antigüedad = Año_actual - Año_contratacion
```

### Pero debe ser dinámico

> *"Si ejecutamos esto en 2023, debe dar resultados de 2023. Si lo ejecutamos en 2024, debe funcionar sin cambiar el código."*

---

## Método 1: AGE() — Diferencia Legible

### Sintaxis

```sql
AGE(fecha_fin, fecha_inicio)
AGE(fecha)  -- asume fecha_fin = CURRENT_DATE
```

### Ejemplo

```sql
SELECT 
    name,
    hire_date,
    AGE(CURRENT_DATE, hire_date) AS antiguedad_completa
FROM employees;
```

**Resultado:**

| name | hire_date | antiguedad_completa |
|------|-----------|---------------------|
| John | 1995-06-15 | 28 years 1 month 20 days |
| Jane | 2000-01-04 | 23 years 6 months 10 days |

> *"AGE() devuelve un intervalo en formato legible: 'X years X months X days'."*

---

## Método 2: EXTRACT + AGE — Solo Años

### Extraer solo los años de AGE()

```sql
SELECT 
    name,
    hire_date,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date)) AS antiguedad_anios
FROM employees
ORDER BY hire_date;
```

**Resultado (en 2023):**

| name | hire_date | antiguedad_anios |
|------|-----------|------------------|
| John | 1995-06-15 | 28 |
| Jane | 2000-01-04 | 23 |

### Problema con EXTRACT

> *"EXTRACT devuelve un NUMERIC. Para ciertas operaciones, necesitarás castearlo a INTEGER."*

```sql
EXTRACT(YEAR FROM AGE(...))::INTEGER AS antiguedad_anios
```

---

## Método 3: Cálculo Manual con EXTRACT y CURRENT_DATE

### Diferencia de años (sin AGE)

```sql
SELECT 
    name,
    hire_date,
    EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM hire_date) AS antiguedad_aprox
FROM employees;
```

### Limitación

| Problema | Ejemplo |
|----------|---------|
| Solo considera años, no meses | Contratado en diciembre 2022, hoy enero 2023 → da 1 año (incorrecto) |

**Solución:** Usar `AGE()` para precisión o agregar condiciones de mes/día.

---

## Método 4: MAKE_INTERVAL + EXTRACT (Cálculo Dinámico)

### La fórmula completa (dinámica)

```sql
SELECT 
    name,
    hire_date,
    EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM hire_date) AS años_calculados
FROM employees;
```

### Inconveniente de no usar MAKE_INTERVAL

> *"Si estamos en 2023, da 23 años. Si estamos en 2024, da 24. Pero no podemos usarlo directamente para sumar porque necesitamos MAKE_INTERVAL."*

---

## La Tarea: Actualización Masiva de Fechas

### Enunciado

> *"Actualicen la tabla employees y sumen la cantidad de años correspondiente al año actual."*

**Regla:** Si estamos en 2023 → sumar 23 años. Si estamos en 2024 → sumar 24 años.

### La clave: Verificar con SELECT antes de UPDATE

> *"Antes de hacer una actualización masiva, siempre hagan una prueba con SELECT."*

---

## Paso 1: Verificación con SELECT

```sql
-- Ver qué vamos a actualizar antes de ejecutar
SELECT 
    name,
    hire_date AS fecha_original,
    hire_date + MAKE_INTERVAL(years => 23) AS fecha_actualizada
FROM employees;
```

**Resultado (2023):**

| name | fecha_original | fecha_actualizada |
|------|----------------|-------------------|
| John | 1995-06-15 | 2018-06-15 |
| Jane | 2000-01-04 | 2023-01-04 |

---

## Paso 2: Ejecutar el UPDATE

```sql
UPDATE employees 
SET hire_date = hire_date + MAKE_INTERVAL(years => 23)
WHERE hire_date IS NOT NULL;
```

### Versión dinámica (sin hardcodear el año)

```sql
-- Calcular los años a sumar dinámicamente
WITH años_a_sumar AS (
    SELECT EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER - 2000 AS años
)
UPDATE employees 
SET hire_date = hire_date + MAKE_INTERVAL(years => (SELECT años FROM años_a_sumar));
```

---

## Paso 3: Verificar el Resultado

```sql
-- Calcular nueva antigüedad (debería ser 0 para los más recientes)
SELECT 
    name,
    hire_date,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date)) AS antiguedad_actualizada
FROM employees
ORDER BY antiguedad_actualizada;
```

**Resultado esperado:**

| name | hire_date | antiguedad_actualizada |
|------|-----------|----------------------|
| Jane | 2023-01-04 | 0 |
| Bob | 2022-03-10 | 1 |
| Alice | 2021-07-20 | 2 |

---

## La Regla de Oro: SELECT Antes de UPDATE

### Procedimiento seguro

| Paso | Acción | Propósito |
|------|--------|-----------|
| 1 | `SELECT` con la misma lógica que el `UPDATE` | Verificar qué se va a modificar |
| 2 | Analizar resultados | Confirmar que es correcto |
| 3 | Ejecutar `UPDATE` | Aplicar cambios |
| 4 | `SELECT` de verificación post-UPDATE | Confirmar que todo salió bien |

### Ejemplo del instructor

```sql
-- ❌ No hacer esto directamente
UPDATE employees SET hire_date = hire_date + INTERVAL '23 years';

-- ✅ Hacer esto primero
SELECT 
    hire_date,
    hire_date + INTERVAL '23 years' AS nueva_fecha
FROM employees;

-- ✅ Luego el UPDATE
UPDATE employees SET hire_date = hire_date + INTERVAL '23 years';
```

---

## Problemas Comunes y Soluciones

### Problema 1: Diferentes años para diferentes empleados

```sql
-- Sumar años según el año de contratación (ejemplo avanzado)
UPDATE employees 
SET hire_date = hire_date + MAKE_INTERVAL(years => EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER - 2000);
```

### Problema 2: CAST necesario

```sql
-- EXTRACT devuelve NUMERIC, MAKE_INTERVAL necesita INTEGER
MAKE_INTERVAL(years => EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER)
```

### Problema 3: Recuperación si algo sale mal

> *"Si algo sale mal, tengan un respaldo o vuelvan a cargar la base de datos desde los scripts de la Sección 1."*

---

## Resumen de Funciones para Diferencia de Fechas

| Función | Resultado | Ejemplo |
|---------|-----------|---------|
| `AGE(fecha)` | Intervalo legible | `28 years 1 mon 20 days` |
| `AGE(fecha1, fecha2)` | Intervalo entre fechas | `AGE(CURRENT_DATE, hire_date)` |
| `EXTRACT(YEAR FROM AGE(...))` | Solo años (como NUMERIC) | `28` |
| `EXTRACT(YEAR FROM AGE(...))::INTEGER` | Solo años (como INTEGER) | `28` |
| `CURRENT_DATE - hire_date` | Días (como INTEGER) | `10234` |

---

## Frases Clave del Instructor

> *"Es importante tratar de hacer estos queries de manera dinámica, especialmente si van a estar en funciones o procedimientos almacenados."*

> *"Antes de hacer una actualización masiva, siempre hagan una prueba con SELECT."*

> *"Si meten la pata y sale mal, van a tener que hacer respaldos o volcar información. Es difícil recuperarse."*

> *"Estas cosas tienen que salir bien a la primera. Siempre verifiquen con SELECT antes de UPDATE."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Diferencia legible** | `AGE(CURRENT_DATE, hire_date)` |
| **Solo años** | `EXTRACT(YEAR FROM AGE(...))` |
| **Casteo necesario** | `::INTEGER` para MAKE_INTERVAL |
| **Regla de oro** | Verificar con `SELECT` antes de `UPDATE` |
| **Tarea** | Actualizar `hire_date` sumando años dinámicamente |
| **Riesgo** | Actualización masiva destructiva |
| **Recuperación** | Recargar datos desde scripts iniciales |

---

> **Tip Final del DBA Senior:**
>
> La diferencia entre fechas es una operación cotidiana. El 90% de mis consultas con fechas usan `AGE()` o `EXTRACT(YEAR FROM AGE(...))`.
>
> **Mi receta para calcular edades/antigüedades:**
> ```sql
> -- Edad exacta en años (hoy es el cumpleaños de referencia)
> SELECT 
>     name,
>     birth_date,
>     EXTRACT(YEAR FROM AGE(CURRENT_DATE, birth_date)) AS edad
> FROM people;
> ```
>
> **Diferencia en días (para alertas de vencimiento):**
> ```sql
> -- Días restantes para vencimiento
> SELECT 
>     product,
>     expiry_date,
>     (expiry_date - CURRENT_DATE) AS dias_restantes
> FROM inventory
> WHERE expiry_date >= CURRENT_DATE
> ORDER BY dias_restantes ASC;
> ```
>
> **Sobre la actualización masiva:** El instructor tiene razón en ser precavido. En producción, mi procedimiento es:
> ```sql
> BEGIN;  -- Transacción por si algo falla
> 
> -- 1. Verificar
> SELECT COUNT(*) FROM employees WHERE hire_date IS NOT NULL;
> 
> -- 2. Previsualizar cambios
> SELECT hire_date, hire_date + INTERVAL '23 years' 
> FROM employees LIMIT 10;
> 
> -- 3. Ejecutar
> UPDATE employees SET hire_date = hire_date + INTERVAL '23 years';
> 
> -- 4. Verificar resultado
> SELECT COUNT(*) FROM employees WHERE hire_date > CURRENT_DATE;
> 
> -- 5. Si todo bien:
> COMMIT;
> -- Si algo mal:
> ROLLBACK;
> ```
>
> **Próxima clase:** Ejercicios prácticos de integración de fechas con JOINS y funciones agregadas.