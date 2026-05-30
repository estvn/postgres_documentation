# Condicionales (IF) y Manejo de Excepciones (RAISE EXCEPTION) en Funciones PL/pgSQL

**Objetivos:**

- Implementar estructuras condicionales `IF-THEN-ELSE` dentro de funciones
- Asignar valores condicionalmente usando `:=`
- Lanzar excepciones con `RAISE EXCEPTION` cuando se detectan situaciones inválidas
- Comprender cuándo es mejor retornar un valor por defecto vs lanzar una excepción
- Preparar el terreno para usar `ROWTYPE` (variables de tipo fila)

---

## El Problema: Valores Negativos en el Aumento Salarial

### Situación detectada

Para el empleado 206, el salario actual supera el máximo permitido para su puesto:

| employee_id | salary | max_salary | posible_aumento |
|-------------|--------|------------|-----------------|
| 206 | 9300 | 9000 | **-300** (negativo) |

> *"Necesitamos tratar ese número negativo. Que cualquier persona cuyo salario sea mayor al máximo salario que puede tener ese puesto, devuelva 0."*

---

## Solución 1: Retornar 0 (Condicional IF)

### Sintaxis IF en PL/pgSQL

```sql
IF condicion THEN
    -- código si es verdadero
ELSE
    -- código si es falso (opcional)
END IF;
```

### Implementación

```sql
CREATE OR REPLACE FUNCTION max_raise_2(emp_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    employee_job_id INTEGER;
    current_salary NUMERIC(8,2);
    job_max_salary NUMERIC(8,2);
    possible_raise NUMERIC(8,2);
BEGIN
    -- Obtener job_id y salary
    SELECT job_id, salary
    INTO employee_job_id, current_salary
    FROM employees
    WHERE employee_id = emp_id;
    
    -- Obtener max_salary del puesto
    SELECT max_salary
    INTO job_max_salary
    FROM jobs
    WHERE job_id = employee_job_id;
    
    -- Calcular aumento posible
    possible_raise := job_max_salary - current_salary;
    
    -- Si es negativo, retornar 0
    IF possible_raise < 0 THEN
        possible_raise := 0;
    END IF;
    
    RETURN possible_raise;
END;
$$ LANGUAGE plpgsql;
```

### Estilo: Paréntesis en la condición

> *"A mí me gusta poner esto entre paréntesis. No es obligatorio, pero me gusta ponerlo."*

```sql
IF (possible_raise < 0) THEN
    possible_raise := 0;
END IF;
```

---

## Comparación de Operadores de Asignación

### PL/pgSQL flexible

| Operador | Significado | Ejemplo |
|----------|-------------|---------|
| `:=` | Asignación (estándar PL/pgSQL) | `possible_raise := 0;` |
| `=` | Asignación (también funciona, menos común) | `possible_raise = 0;` |

> *"PL/pgSQL es bien flexible. Hay muchas sintaxis. Mi recomendación sería: memoriza una, y luego adáptala al estándar de tu empresa."*

---

## Resultado Esperado

### Para empleado 206 (salario excede el máximo)

| employee_id | salary | max_salary | max_raise_2 |
|-------------|--------|------------|-------------|
| 206 | 9300 | 9000 | **0** |

### Para empleados normales

| employee_id | salary | max_salary | max_raise_2 |
|-------------|--------|------------|-------------|
| 202 | 6000 | 10000 | 4000 |
| 203 | 7000 | 10000 | 3000 |

---

## Solución 2: Lanzar Excepción (RAISE EXCEPTION)

### ¿Cuándo usar excepción en lugar de retornar 0?

| Enfoque | Cuándo usar |
|---------|-------------|
| **Retornar 0** | La situación es manejable, se puede continuar |
| **Lanzar excepción** | La situación es un error que no debería ocurrir |

> *"Si alguien me dice que nunca iba a tener un caso donde el salario sea mayor al máximo, entonces si algo así sucede, no quiero que se ejecute mi función. Lancemos una excepción."*

### Sintaxis RAISE EXCEPTION

```sql
RAISE EXCEPTION 'mensaje de error';
```

### Con valores dinámicos (placeholder `%`)

```sql
RAISE EXCEPTION 'Empleado % tiene salario mayor al máximo', emp_id;
```

### Implementación

```sql
CREATE OR REPLACE FUNCTION max_raise_2(emp_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    employee_job_id INTEGER;
    current_salary NUMERIC(8,2);
    job_max_salary NUMERIC(8,2);
    possible_raise NUMERIC(8,2);
BEGIN
    SELECT job_id, salary
    INTO employee_job_id, current_salary
    FROM employees
    WHERE employee_id = emp_id;
    
    SELECT max_salary
    INTO job_max_salary
    FROM jobs
    WHERE job_id = employee_job_id;
    
    possible_raise := job_max_salary - current_salary;
    
    IF possible_raise < 0 THEN
        RAISE EXCEPTION 'Empleado % tiene salario mayor al max_salary del puesto', emp_id;
    END IF;
    
    RETURN possible_raise;
END;
$$ LANGUAGE plpgsql;
```

---

## Uso de Placeholders en RAISE

### Formato

```sql
RAISE EXCEPTION 'texto con % donde % quieras %', valor1, valor2, valor3;
```

### Ejemplos

```sql
-- Un placeholder
RAISE EXCEPTION 'Empleado % inválido', emp_id;

-- Múltiples placeholders
RAISE EXCEPTION 'Empleado % (nombre: %) tiene salario mayor al máximo', emp_id, emp_name;

-- Con más detalles
RAISE EXCEPTION 'Error: salario % excede el máximo % para el puesto %', current_salary, job_max_salary, employee_job_id;
```

### Resultado al ejecutar

```sql
SELECT max_raise_2(206);
```

**Mensaje de error:**
```
ERROR: Empleado 206 tiene salario mayor al max_salary del puesto
```

---

## Limitación: Necesidad de Más Variables

### El problema

Para mostrar el **nombre** del empleado en el mensaje de error, necesitaríamos otra variable.

```sql
-- Necesitaríamos declarar
DECLARE
    employee_name VARCHAR(100);
    -- ...
```

> *"Si quisiera el nombre del empleado, significaría que tengo que almacenar el nombre en otra variable. Eso puede ser algo incómodo."*

### La solución: ROWTYPE

```sql
DECLARE
    emp_record employees%ROWTYPE;  -- Toda la fila del empleado
BEGIN
    SELECT * INTO emp_record FROM employees WHERE employee_id = emp_id;
    -- Ahora accedes a emp_record.job_id, emp_record.salary, emp_record.first_name, etc.
END;
```

Veremos `ROWTYPE` en detalle en la próxima clase.

---

## Comparativa de Enfoques

| Situación | Retornar 0 | RAISE EXCEPTION |
|-----------|-----------|-----------------|
| Salario excede el máximo | ✅ 0 | ❌ Error |
| Empleado no encontrado | ❌ NULL | ✅ Excepción |
| Cálculo normal | ✅ Valor positivo | ✅ Valor positivo |
| Impacto en aplicación | Continúa (quizás sin saber) | La aplicación recibe el error |
| Cuándo usar | Validaciones suaves | Validaciones duras |

---

## Sintaxis Completa de IF (Avance)

```sql
-- IF simple
IF condicion THEN
    -- código
END IF;

-- IF-ELSE
IF condicion THEN
    -- código si verdadero
ELSE
    -- código si falso
END IF;

-- IF-ELSIF-ELSE (múltiples condiciones)
IF condicion1 THEN
    -- código
ELSIF condicion2 THEN
    -- código
ELSE
    -- código
END IF;
```

---

## Frases Clave del Instructor

> *"Necesitamos tratar ese número negativo. Que cualquier persona cuyo salario sea mayor al máximo salario que puede tener ese puesto, devuelva 0."*

> *"Si es menor a 0, then, possible_raise = 0. Esto se siente como el lenguaje de programación de hace muchos años."*

> *"PL/pgSQL es bien flexible. Hay muchas sintaxis. Memoriza una, y luego adáptala al estándar de tu empresa."*

> *"Si algo así sucede, no quiero que se ejecute mi función. Lancemos una excepción."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Condicional** | `IF condition THEN ... END IF` |
| **Asignación** | `variable := valor` o `variable = valor` |
| **Retornar 0** | `possible_raise := 0` cuando es negativo |
| **Lanzar excepción** | `RAISE EXCEPTION 'mensaje', variable` |
| **Placeholder** | `%` en el mensaje, reemplazado por valores |
| **Cuándo usar** | Excepción para errores "no debería pasar" |
| **Próxima clase** | `ROWTYPE` para manejar filas completas |

---

> **Tip Final del DBA Senior:**
>
> La decisión entre retornar un valor por defecto vs lanzar una excepción es una cuestión de **diseño** y **contrato** de la función.
>
> **Mi criterio:**
>
> ```sql
> -- ❌ Mala práctica: lanzar excepción por algo previsible
> IF salary < 0 THEN
>     RAISE EXCEPTION 'El salario no puede ser negativo';
> END IF;
> 
> -- ✅ Bueno: retornar NULL o 0 para valores no encontrados
> IF NOT FOUND THEN
>     RETURN NULL;  -- o RETURN 0
> END IF;
> 
> -- ✅ Bueno: lanzar excepción para violaciones de reglas de negocio
> IF current_salary > job_max_salary THEN
>     RAISE EXCEPTION 'Salario % excede el máximo % para puesto %', 
>                     current_salary, job_max_salary, employee_job_id;
> END IF;
> ```
>
> **Sobre `ROWTYPE`:** Es la herramienta perfecta cuando necesitas acceder a múltiples columnas de una fila. En lugar de declarar 10 variables, declaras una sola variable que contiene toda la fila.
>
> **Próxima clase:** `ROWTYPE` para manejar registros completos, y `PERFORM` para ejecutar queries sin retornar resultados.