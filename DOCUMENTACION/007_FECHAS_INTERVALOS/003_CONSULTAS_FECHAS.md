# Consultas con Rangos de Fechas — Comparaciones, BETWEEN y Agregaciones

**Objetivos:**

- Comprender que las fechas se comportan como datos comparables (mayor, menor, rangos)
- Utilizar operadores de comparación (`>`, `<`, `>=`, `<=`) con fechas
- Aplicar `BETWEEN` para rangos inclusivos
- Usar funciones agregadas (`MIN`, `MAX`) para encontrar fechas extremas
- Identificar el problema del "código duro" (hardcoding) en fechas
- Preparar el camino para consultas dinámicas con intervalos

---

## Las Fechas como Datos Comparables

### Concepto fundamental

> *"El tipo DATE no es más que un número. No es un string, no es nada especial. Es como cualquier otro campo. Pueden hacer consultas sobre si una fecha es mayor, si es menor, si está en un rango."*

| Operador | Significado | Ejemplo |
|----------|-------------|---------|
| `>` | Después de | `hire_date > '1998-05-01'` |
| `<` | Antes de | `hire_date < '2000-01-01'` |
| `>=` | Desde inclusive | `hire_date >= '1995-01-01'` |
| `<=` | Hasta inclusive | `hire_date <= '2000-12-31'` |
| `=` | Exactamente | `hire_date = '1998-05-15'` |

---

## Formato de Fechas en Consultas

### Depende de la configuración

> *"Cómo se pone la fecha depende de cómo esté configurado el motor de base de datos. En este caso, año-mes-día."*

```sql
-- Formato estándar ISO (recomendado)
WHERE hire_date > '1998-05-01'

-- Alternativa con función DATE()
WHERE hire_date > DATE('1998-05-01')
```

> *"He visto personas que ponen DATE() para asegurarse, pero no es necesario porque está implícito. Es importante saberlo."*

---

## Ejemplos Básicos

### Empleados contratados después de cierta fecha

```sql
SELECT employee_id, name, hire_date
FROM employees
WHERE hire_date > '1998-05-01'
ORDER BY hire_date ASC;
```

### Ordenamiento

```sql
-- Ascendente: del más antiguo al más nuevo
ORDER BY hire_date ASC;

-- Descendente: del más nuevo al más antiguo
ORDER BY hire_date DESC;
```

---

## Funciones Agregadas con Fechas

### MAX() — Empleado más nuevo (fecha más alta)

```sql
SELECT MAX(hire_date) AS fecha_empleado_mas_nuevo
FROM employees;
```

### MIN() — Empleado más antiguo (fecha más baja)

```sql
SELECT MIN(hire_date) AS fecha_primer_empleado
FROM employees;
```

### Encontrar el registro completo del empleado más nuevo

```sql
-- Usando subquery
SELECT * FROM employees
WHERE hire_date = (SELECT MAX(hire_date) FROM employees);

-- Usando ORDER BY + LIMIT
SELECT * FROM employees
ORDER BY hire_date DESC
LIMIT 1;
```

---

## Rangos con BETWEEN

### Sintaxis

```sql
WHERE fecha BETWEEN 'fecha_inicio' AND 'fecha_fin'
```

### Característica clave: BETWEEN es inclusivo

> *"BETWEEN es inclusivo. Si una persona está en la fecha específica, esa fecha va a mostrarse."*

```sql
-- Incluye empleados con hire_date = '2000-01-04'
SELECT * FROM employees
WHERE hire_date BETWEEN '2000-01-01' AND '2000-01-04';
```

### Comparación de métodos

| Condición | Incluye límites |
|-----------|-----------------|
| `BETWEEN 'A' AND 'B'` | ✅ Sí (inclusivo) |
| `> 'A' AND < 'B'` | ❌ No (exclusivo) |
| `>= 'A' AND <= 'B'` | ✅ Sí (inclusivo) |

---

## El Problema del Código Duro (Hardcoding)

### Lo que NO debemos hacer

```sql
-- ❌ Código duro: hay que cambiar el año manualmente cada vez
SELECT * FROM employees
WHERE hire_date BETWEEN '2022-01-01' AND '2022-12-31';
```

### El desafío

> *"Si es un procedimiento que queremos hacer periódicamente, no queremos tener que cambiar el query cada año. No queremos tener código duro."*

### Escenario

| Año | Consulta necesitaría cambiar a... |
|-----|----------------------------------|
| 2023 | `BETWEEN '2022-01-01' AND '2022-12-31'` |
| 2024 | `BETWEEN '2023-01-01' AND '2023-12-31'` |
| 2025 | `BETWEEN '2024-01-01' AND '2024-12-31'` |

> *"Si está en un procedimiento almacenado o en una función, no queremos cambiar el código cada año."*

---

## La Solución Preliminar: EXTRACT

### Empleados contratados el año pasado (dinámico)

```sql
-- Usando EXTRACT (sin hardcodear)
SELECT * FROM employees
WHERE EXTRACT(YEAR FROM hire_date) = EXTRACT(YEAR FROM CURRENT_DATE) - 1;
```

### ¿Por qué esto funciona?

| Componente | Valor en 2024 | Valor en 2025 |
|------------|---------------|---------------|
| `EXTRACT(YEAR FROM CURRENT_DATE)` | 2024 | 2025 |
| `- 1` | 2023 | 2024 |
| `EXTRACT(YEAR FROM hire_date) = ...` | Empleados de 2023 | Empleados de 2024 |

**El query no necesita cambios.**

---

## Lo que Veremos en la Próxima Clase

### Intervalos para consultas más flexibles

```sql
-- Empleados contratados en los últimos 12 meses (rolling window)
SELECT * FROM employees
WHERE hire_date >= CURRENT_DATE - INTERVAL '1 year';

-- Empleados contratados el año calendario anterior
SELECT * FROM employees
WHERE hire_date >= DATE_TRUNC('year', CURRENT_DATE) - INTERVAL '1 year'
  AND hire_date < DATE_TRUNC('year', CURRENT_DATE);
```

> *"Les voy a enseñar un par de cosillas con intervalos en la próxima clase."*

---

## Resumen de la Sesión

| Operador/Función | Propósito | Ejemplo |
|------------------|-----------|---------|
| `>` | Fecha después de | `hire_date > '1998-05-01'` |
| `<` | Fecha antes de | `hire_date < '2000-01-01'` |
| `BETWEEN` | Rango inclusivo | `hire_date BETWEEN '1990-01-01' AND '2000-12-31'` |
| `MAX(hire_date)` | Empleado más nuevo | `MAX(hire_date)` |
| `MIN(hire_date)` | Empleado más antiguo | `MIN(hire_date)` |
| `EXTRACT(YEAR FROM ...)` | Extraer año | `EXTRACT(YEAR FROM hire_date)` |
| `CURRENT_DATE` | Fecha actual del sistema | `CURRENT_DATE` |

---

## Frases Clave del Instructor

> *"El tipo DATE no es más que un número. Es como cualquier otro campo."*

> *"Pueden hacer consultas sobre si una fecha es mayor, si es menor, si está en un rango. No hay nada que aprender, simplemente se usa de esta forma."*

> *"He visto personas que ponen DATE() para asegurarse, pero no es necesario porque está implícito."*

> *"BETWEEN es inclusivo. Si una persona está en esa fecha específica, esa fecha va a mostrarse."*

> *"No queremos tener código duro. No queremos tener que cambiar el query cada año."*

> *"Les voy a enseñar un par de cosillas con intervalos en la próxima clase."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Naturaleza de DATE** | Comparable como número (mayor, menor, rangos) |
| **Formato estándar** | `'YYYY-MM-DD'` |
| `BETWEEN` | Inclusivo (incluye ambos límites) |
| `MAX(hire_date)` | Fecha más alta → empleado más nuevo |
| `MIN(hire_date)` | Fecha más baja → empleado más antiguo |
| **Problema** | Hardcoding (código duro) en fechas |
| **Solución preliminar** | `EXTRACT(YEAR FROM hire_date) = EXTRACT(YEAR FROM CURRENT_DATE) - 1` |
| **Próxima clase** | Intervalos para consultas dinámicas más potentes |

---

> **Tip Final del DBA Senior:**
>
> El hardcoding de fechas es uno de los errores más comunes que veo en código de producción.
>
> **Ejemplo de lo que NO hacer:**
> ```sql
> -- Alguien escribió esto en 2022 y en 2024 sigue funcionando mal
> SELECT * FROM orders WHERE order_date BETWEEN '2022-01-01' AND '2022-12-31';
> -- En 2024, esto sigue mostrando datos de 2022
> ```
>
> **La regla de oro:** Si tu consulta tiene un año fijo (2023, 2024), está mal. Debe ser dinámica.
>
> **Sobre BETWEEN y TIMESTAMP:** Cuando trabajes con `TIMESTAMP` (fecha + hora), `BETWEEN` puede no incluir el último día completo:
> ```sql
> -- Esto NO incluye registros del 2024-12-31 con hora > 00:00
> WHERE created_at BETWEEN '2024-01-01' AND '2024-12-31'
> 
> -- Esto SÍ incluye el día completo
> WHERE created_at >= '2024-01-01' AND created_at < '2025-01-01'
> ```
>
> **Próxima clase:** Intervalos (`INTERVAL`) y `DATE_TRUNC` para consultas como "empleados del año pasado", "últimos 30 días" y "próximos vencimientos" sin hardcodear.