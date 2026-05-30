# Funciones con Múltiples Variables y Queries Internos — Cálculo de Aumento Salarial

**Objetivos:**

- Declarar y utilizar múltiples variables dentro de una función PL/pgSQL
- Ejecutar queries internos y almacenar resultados en variables
- Comprender la diferencia entre `INTO` para asignar valores a variables
- Calcular valores derivados a partir de datos de múltiples tablas
- Identificar casos donde múltiples pasos son necesarios (vs un solo query)

---

## El Problema: Calcular el Aumento Salarial Posible

### Contexto

Tenemos dos tablas:
- `employees`: contiene `employee_id`, `salary`, `job_id`
- `jobs`: contiene `job_id`, `max_salary` (salario máximo permitido para ese puesto)

### Objetivo

Calcular cuánto puede aumentar el salario de un empleado:
```
posible_aumento = max_salary_del_puesto - salario_actual
```

Si el resultado es negativo, significa que ya supera el máximo (problema).

---

## Estructura de la Función con Múltiples Variables

### Declaración de variables

```sql
CREATE OR REPLACE FUNCTION max_raise_2(emp_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    employee_job_id INTEGER;
    current_salary NUMERIC(8,2);
    job_max_salary NUMERIC(8,2);
    possible_raise NUMERIC(8,2);
BEGIN
    -- Cuerpo de la función
END;
$$ LANGUAGE plpgsql;
```

### Componentes

| Variable | Tipo | Propósito |
|----------|------|-----------|
| `employee_job_id` | INTEGER | Almacena el job_id del empleado |
| `current_salary` | NUMERIC(8,2) | Salario actual del empleado |
| `job_max_salary` | NUMERIC(8,2) | Salario máximo permitido para el puesto |
| `possible_raise` | NUMERIC(8,2) | Cálculo del aumento posible |

---

## Paso 1: Obtener Datos del Empleado (SELECT INTO)

### Sintaxis `SELECT ... INTO`

```sql
SELECT job_id, salary
INTO employee_job_id, current_salary
FROM employees
WHERE employee_id = emp_id;
```

### Explicación

| Componente | Significado |
|------------|-------------|
| `SELECT job_id, salary` | Columnas a seleccionar (en orden) |
| `INTO employee_job_id, current_salary` | Variables donde almacenar los valores |
| `FROM employees WHERE employee_id = emp_id` | Query que devuelve una fila |

> *"Voy a almacenar en employee_job_id y current_salary, en el mismo orden de las columnas que estoy seleccionando."*

### Advertencia importante

> *"Cuando ya van a tomar más de una columna, recomendaría que mejor lo hagamos con un ROWTYPE (próxima clase)."*

---

## Paso 2: Obtener el Salario Máximo del Puesto

```sql
SELECT max_salary
INTO job_max_salary
FROM jobs
WHERE job_id = employee_job_id;
```

### Resultado

Esta consulta obtiene el límite salarial máximo para el puesto del empleado.

---

## Paso 3: Calcular el Aumento Posible

```sql
possible_raise := job_max_salary - current_salary;
```

### Operador de asignación en PL/pgSQL

| Operador | Significado |
|----------|-------------|
| `:=` | Asignación (PL/pgSQL) |
| `=` | Comparación (en condiciones) |

> *"No me gusta la barra lateral, lo tenemos todo en esa línea."*

---

## Paso 4: Retornar el Resultado

```sql
RETURN possible_raise;
```

---

## Función Completa

```sql
CREATE OR REPLACE FUNCTION max_raise_2(emp_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    employee_job_id INTEGER;
    current_salary NUMERIC(8,2);
    job_max_salary NUMERIC(8,2);
    possible_raise NUMERIC(8,2);
BEGIN
    -- Obtener job_id y salary del empleado
    SELECT job_id, salary
    INTO employee_job_id, current_salary
    FROM employees
    WHERE employee_id = emp_id;
    
    -- Obtener el max_salary para ese puesto
    SELECT max_salary
    INTO job_max_salary
    FROM jobs
    WHERE job_id = employee_job_id;
    
    -- Calcular el aumento posible
    possible_raise := job_max_salary - current_salary;
    
    RETURN possible_raise;
END;
$$ LANGUAGE plpgsql;
```

---

## Uso de la Función

### Llamada directa

```sql
SELECT max_raise_2(202);  -- Ejemplo: 700
SELECT max_raise_2(206);  -- Ejemplo: -300 (si excede el máximo)
```

### Uso en consulta

```sql
SELECT 
    employee_id,
    first_name,
    salary,
    max_raise_2(employee_id) AS posible_aumento
FROM employees
WHERE department_id = 50;
```

---

## ¿Por Qué Múltiples Pasos en Vez de un Solo Query?

### Un solo query (más eficiente)

```sql
SELECT 
    j.max_salary - e.salary AS possible_raise
FROM employees e
JOIN jobs j ON e.job_id = j.job_id
WHERE e.employee_id = emp_id;
```

### ¿Cuándo usar múltiples pasos?

| Situación | Recomendación |
|-----------|---------------|
| Lógica simple, una tabla | Un solo query ✅ |
| Validaciones intermedias | Múltiples pasos |
| Necesitas auditar/loggear pasos | Múltiples pasos |
| Datos de diferentes fuentes/servidores | Múltiples pasos |
| El query es demasiado complejo de leer | Múltiples pasos (legibilidad) |

> *"No siempre van a poder tener todo en el mismo query. Muchas veces van a ocupar diferentes pasos."*

---

## El Problema de los Valores Negativos

### Escenario problemático

Si `current_salary` ya supera `job_max_salary`, el cálculo da negativo.

| employee_id | salary | max_salary | posible_aumento |
|-------------|--------|------------|-----------------|
| 206 | 9300 | 9000 | -300 |

> *"No puede ser posible que a una persona le vayan a pagar con números negativos. Ahí ya nos cae el sindicato encima."*

### Lo que viene en la próxima clase

| Solución | Implementación |
|----------|----------------|
| Lanzar excepción | `RAISE EXCEPTION` |
| Retornar 0 | `IF ... THEN RETURN 0` |
| No permitir actualización | Validar antes de UPDATE |

---

## SELECT INTO vs ROWTYPE (Avance)

### Múltiples variables (actual)

```sql
SELECT job_id, salary
INTO employee_job_id, current_salary
FROM employees ...
```

### Usando ROWTYPE (más limpio para muchas columnas)

```sql
DECLARE
    emp_record employees%ROWTYPE;
BEGIN
    SELECT * INTO emp_record FROM employees WHERE employee_id = emp_id;
    -- Ahora accedes a emp_record.job_id, emp_record.salary, etc.
END;
```

Veremos `ROWTYPE` en detalle en la próxima clase.

---

## Errores Comunes y Soluciones

| Error | Causa | Solución |
|-------|-------|----------|
| `column "x" does not exist` | Nombre de variable incorrecto | Verificar mayúsculas/minúsculas |
| `query returned no rows` | employee_id no existe | Manejar con `IF NOT FOUND` |
| `query returned multiple rows` | Más de una fila en SELECT INTO | Usar `LIMIT 1` o `SELECT DISTINCT` |
| Tipo de dato incorrecto | `NUMERIC` vs `INTEGER` | Usar tipos compatibles |

---

## Frases Clave del Instructor

> *"No siempre van a poder tener todo en el mismo query. Muchas veces van a ocupar diferentes pasos."*

> *"Cuando ya van a tomar más de una columna, recomendaría que mejor lo hagamos con un ROWTYPE."*

> *"Voy a almacenar en employee_job_id y current_salary, en el mismo orden de las columnas que estoy seleccionando."*

> *"No puede ser posible que a una persona le vayan a pagar con números negativos. Ahí ya nos cae el sindicato encima."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Variables** | `DECLARE` con tipos específicos |
| **SELECT INTO** | Almacena resultados de query en variables |
| **Múltiples columnas** | `SELECT col1, col2 INTO var1, var2` |
| **Asignación** | `variable := valor` |
| **Cálculo** | `possible_raise := job_max_salary - current_salary` |
| **Problema** | Valores negativos (excede máximo salarial) |
| **Próxima clase** | Condicionales (IF), excepciones, ROWTYPE |

---

> **Tip Final del DBA Senior:**
>
> `SELECT INTO` es una de las construcciones más útiles en PL/pgSQL, pero tiene sus riesgos.
>
> **Mis reglas para `SELECT INTO`:**
>
> ```sql
> -- 1. Siempre verificar si la consulta devolvió una fila
> SELECT salary INTO current_salary FROM employees WHERE employee_id = emp_id;
> IF NOT FOUND THEN
>     RAISE EXCEPTION 'Empleado % no encontrado', emp_id;
> END IF;
> 
> -- 2. Usar ROWTYPE para múltiples columnas (más limpio)
> DECLARE
>     emp_record employees%ROWTYPE;
> BEGIN
>     SELECT * INTO emp_record FROM employees WHERE employee_id = emp_id;
>     -- Accede como emp_record.job_id, emp_record.salary
> END;
> 
> -- 3. Para consultas que pueden devolver NULL, usar COALESCE
> SELECT COALESCE(MAX(salary), 0) INTO max_salary FROM employees;
> ```
>
> **Próxima clase:** Condicionales (`IF-THEN-ELSE`), manejo de excepciones (`RAISE EXCEPTION`), y `ROWTYPE` para manejar filas completas.