# CASE — Clasificación Condicional para Rangos de Antigüedad

**Objetivos:**

- Utilizar `CASE` para clasificar datos en rangos personalizados
- Aplicar condiciones con fechas e intervalos dentro de `CASE`
- Combinar `CASE` con `ORDER BY` para ordenamiento personalizado
- Crear columnas derivadas que faciliten la toma de decisiones
- Entender la estructura básica: `CASE WHEN condición THEN resultado ELSE ... END`

---

## ¿Por qué Usar CASE?

### El problema de los datos "crudos"

```sql
-- Datos crudos: antigüedad en números (0, 1, 2, 13...)
SELECT 
    name,
    hire_date,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date)) AS antiguedad
FROM employees
ORDER BY antiguedad;
```

**Resultado:**

| name | hire_date | antiguedad |
|------|-----------|------------|
| John | 2023-01-04 | 0 |
| Jane | 2022-03-10 | 1 |
| Bob | 2019-07-20 | 4 |
| Alice | 2015-12-01 | 8 |

### La necesidad de clasificación

> *"Si se nos pide que en lugar de números (0, 1, 2) tengamos rangos como 'nuevo', '1-2 años', '3-5 años', etc., para tomar decisiones como aumentos o análisis de personal."*

---

## Estructura de CASE

### Sintaxis básica

```sql
CASE
    WHEN condición1 THEN resultado1
    WHEN condición2 THEN resultado2
    ...
    ELSE resultado_por_defecto
END AS nombre_columna
```

### Ejemplo simple

```sql
SELECT 
    name,
    hire_date,
    CASE
        WHEN hire_date > CURRENT_DATE - INTERVAL '1 year' THEN 'Nuevo'
        ELSE 'Antiguo'
    END AS rango_antiguedad
FROM employees;
```

---

## Implementación con Rangos Múltiples

### Escenario: Clasificar empleados por antigüedad

| Rango | Condición | Etiqueta |
|-------|-----------|----------|
| **A** | Menos de 1 año | "0-1 año" o "Nuevo" |
| **B** | 1 a 3 años | "1-3 años" |
| **C** | 3 a 6 años | "3-6 años" |
| **D** | Más de 6 años | "6+ años" |

### Consulta completa con CASE

```sql
SELECT 
    first_name,
    last_name,
    hire_date,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date)) AS antiguedad,
    CASE
        WHEN hire_date > CURRENT_DATE - INTERVAL '1 year' THEN '0-1 año (Nuevo)'
        WHEN hire_date > CURRENT_DATE - INTERVAL '3 years' THEN '1-3 años'
        WHEN hire_date > CURRENT_DATE - INTERVAL '6 years' THEN '3-6 años'
        ELSE '6+ años (Veterano)'
    END AS rango_antiguedad
FROM employees
ORDER BY hire_date DESC;
```

---

## Desglose de las Condiciones

### ¿Cómo funcionan las condiciones en orden?

```sql
CASE
    WHEN hire_date > CURRENT_DATE - INTERVAL '1 year'  THEN 'Rango A'  -- Menos de 1 año
    WHEN hire_date > CURRENT_DATE - INTERVAL '3 years' THEN 'Rango B'  -- 1 a 3 años
    WHEN hire_date > CURRENT_DATE - INTERVAL '6 years' THEN 'Rango C'  -- 3 a 6 años
    ELSE 'Rango D'  -- Más de 6 años
END
```

### Tabla de evaluación (asumiendo hoy = 2024-01-01)

| Fecha contratación | ¿> 2023-01-01? | ¿> 2021-01-01? | ¿> 2018-01-01? | Rango |
|--------------------|----------------|----------------|----------------|-------|
| 2023-06-15 | ✅ Sí | ✅ Sí | ✅ Sí | **A** (menos de 1 año) |
| 2022-03-10 | ❌ No | ✅ Sí | ✅ Sí | **B** (1-3 años) |
| 2020-07-20 | ❌ No | ❌ No | ✅ Sí | **C** (3-6 años) |
| 2015-12-01 | ❌ No | ❌ No | ❌ No | **D** (más de 6 años) |

> *"La evaluación se detiene en la primera condición verdadera. Por eso el orden de las condiciones es importante."*

---

## CASE con ELSE (Importante)

### Sin ELSE

```sql
CASE
    WHEN condition1 THEN 'A'
    WHEN condition2 THEN 'B'
    -- Si ninguna condición se cumple → NULL
END
```

### Con ELSE

```sql
CASE
    WHEN condition1 THEN 'A'
    WHEN condition2 THEN 'B'
    ELSE 'Otros'  -- Captura todos los casos no cubiertos
END
```

> *"Si no ponemos ELSE y ninguna condición se cumple, el resultado será NULL. Normalmente queremos un valor por defecto."*

---

## Aplicación Práctica: Análisis para Aumentos

### Escenario de negocio

> *"Queremos analizar cuántos empleados hay en cada rango para decidir aumentos."*

```sql
SELECT 
    CASE
        WHEN hire_date > CURRENT_DATE - INTERVAL '1 year' THEN '0-1 año (Sin aumento)'
        WHEN hire_date > CURRENT_DATE - INTERVAL '3 years' THEN '1-3 años (Aumento 5%)'
        WHEN hire_date > CURRENT_DATE - INTERVAL '6 years' THEN '3-6 años (Aumento 10%)'
        ELSE '6+ años (Aumento 15%)'
    END AS categoria_aumento,
    COUNT(*) AS cantidad_empleados,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS porcentaje
FROM employees
GROUP BY categoria_aumento
ORDER BY MIN(hire_date) DESC;
```

---

## CASE con ORDER BY Personalizado

### Ordenar por rango personalizado

```sql
SELECT 
    name,
    CASE
        WHEN hire_date > CURRENT_DATE - INTERVAL '1 year' THEN 1
        WHEN hire_date > CURRENT_DATE - INTERVAL '3 years' THEN 2
        WHEN hire_date > CURRENT_DATE - INTERVAL '6 years' THEN 3
        ELSE 4
    END AS orden_rango,
    CASE
        WHEN hire_date > CURRENT_DATE - INTERVAL '1 year' THEN 'Nuevo'
        WHEN hire_date > CURRENT_DATE - INTERVAL '3 years' THEN '1-3 años'
        WHEN hire_date > CURRENT_DATE - INTERVAL '6 years' THEN '3-6 años'
        ELSE 'Veterano'
    END AS rango
FROM employees
ORDER BY orden_rango;
```

---

## CASE vs Otras Alternativas

| Método | Ventaja | Desventaja |
|--------|---------|------------|
| **CASE** | Flexible, condiciones complejas | Puede ser verboso |
| `DECODE()` (Oracle) | Más compacto | No es estándar, menos legible |
| `IIF()` (SQL Server) | Simple para 2 opciones | Limitado a condiciones binarias |
| Tabla de rangos | Reutilizable, mantenible | Requiere JOIN adicional |

---

## Buenas Prácticas con CASE

| Práctica | ¿Por qué? |
|----------|-----------|
| **Ordenar condiciones de más específica a más general** | La primera condición verdadera gana |
| **Incluir ELSE** | Evitar NULLs inesperados |
| **Usar alias descriptivos** | `AS rango_antiguedad` es mejor que `AS columna` |
| **Probar con SELECT antes de usar en UPDATE** | Verificar que la lógica funciona |
| **Documentar rangos complejos** | Ayuda a quien lea el código después |

---

## Frases Clave del Instructor

> *"Si la persona tiene menos de un año trabajando, que diga 'nuevo'. De 1 a 2 años, '2 años'. De 2 a 4 años, otro rango. Todo se reduce a la toma de decisiones."*

> *"El CASE nos da un control bien fuerte de cómo queremos que estos campos se muestren."*

> *"El orden de las condiciones es importante. La evaluación se detiene en la primera condición verdadera."*

> *"Si no ponemos ELSE y ninguna condición se cumple, el resultado será NULL."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Propósito de CASE** | Clasificar datos en rangos personalizados |
| **Sintaxis** | `CASE WHEN condición THEN resultado ... ELSE ... END` |
| **Caso de uso** | Antigüedad por rangos (nuevo, 1-3 años, 3-6 años, 6+ años) |
| **Condiciones con fechas** | `hire_date > CURRENT_DATE - INTERVAL '1 year'` |
| **Importante** | Orden de condiciones (de más restrictiva a menos) |
| **ELSE** | Captura casos no cubiertos (evita NULLs) |

---

> **Tip Final del DBA Senior:**
>
> `CASE` es una de las herramientas más subestimadas en SQL. Permite transformar datos en información procesable para tomadores de decisiones.
>
> **Ejemplos avanzados de CASE:**
>
> ```sql
> -- 1. Calcular bonificación por antigüedad
> SELECT 
>     name,
>     salary,
>     CASE
>         WHEN hire_date < CURRENT_DATE - INTERVAL '10 years' THEN salary * 0.20
>         WHEN hire_date < CURRENT_DATE - INTERVAL '5 years' THEN salary * 0.10
>         WHEN hire_date < CURRENT_DATE - INTERVAL '2 years' THEN salary * 0.05
>         ELSE 0
>     END AS bonus
> FROM employees;
> 
> -- 2. CASE dentro de agregación
> SELECT 
>     department,
>     COUNT(CASE WHEN gender = 'M' THEN 1 END) AS hombres,
>     COUNT(CASE WHEN gender = 'F' THEN 1 END) AS mujeres
> FROM employees
> GROUP BY department;
> 
> -- 3. CASE en ORDER BY (ordenamiento personalizado)
> SELECT * FROM employees
> ORDER BY 
>     CASE department
>         WHEN 'Sales' THEN 1
>         WHEN 'IT' THEN 2
>         WHEN 'HR' THEN 3
>         ELSE 4
>     END;
> ```
>
> **Próxima clase:** Cierre de la sección de fechas con un ejercicio integrador.