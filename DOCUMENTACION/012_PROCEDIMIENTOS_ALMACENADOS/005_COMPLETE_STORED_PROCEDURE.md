# Procedimiento Almacenado Completo — Aumento Salarial con Historial

**Objetivos:**

- Implementar un procedimiento almacenado que actualice salarios y registre historial
- Calcular porcentajes y montos de aumento dinámicamente
- Utilizar funciones auxiliares (`max_raise`) dentro del procedimiento
- Manejar múltiples operaciones (INSERT y UPDATE) en una sola transacción
- Comprender la importancia del orden de las operaciones

---

## El Problema: Aplicar Aumento Porcentual con Límite

### Contexto

Queremos aplicar un aumento porcentual a **todos** los empleados, pero respetando el límite salarial de cada puesto.

| Concepto | Explicación |
|----------|-------------|
| `percentage` | Porcentaje a aumentar (ej. 5 = 5%) |
| `max_raise(emp_id)` | Aumento máximo posible hasta el tope del puesto |
| `raise_amount` | `max_raise(emp_id) * (percentage / 100)` |
| `new_salary` | `current_salary + raise_amount` |

---

## Estructura del Procedimiento

### Parámetros y variables

```sql
CREATE OR REPLACE PROCEDURE control_raise(p_percentage NUMERIC)
LANGUAGE plpgsql AS $$
DECLARE
    v_real_percentage NUMERIC(8,2);     -- percentage / 100 (ej. 0.05)
    v_total_employees INTEGER;          -- Conteo de empleados afectados
BEGIN
    -- Cuerpo del procedimiento
END;
$$;
```

---

## Paso 1: Declaración del Procedimiento

```sql
CREATE OR REPLACE PROCEDURE control_raise(p_percentage NUMERIC)
LANGUAGE plpgsql AS $$
DECLARE
    v_real_percentage NUMERIC(8,2);
    v_total_employees INTEGER;
BEGIN
    -- Convertir porcentaje (ej. 5 → 0.05)
    v_real_percentage := p_percentage / 100;
    
    -- ... resto del código
    
END;
$$;
```

---

## Paso 2: Insertar Historial (raise_history)

### ¿Qué necesitamos registrar?

| Campo | Fuente |
|-------|--------|
| `raise_date` | `CURRENT_DATE` |
| `employee_id` | De la tabla `employees` |
| `old_salary` | Salario actual del empleado |
| `raise_amount` | `max_raise(emp_id) * v_real_percentage` |
| `percentage` | `p_percentage` (el original, no el decimal) |

### Consulta para INSERT

```sql
INSERT INTO raise_history (
    raise_date,
    employee_id,
    old_salary,
    raise_amount,
    percentage
)
SELECT 
    CURRENT_DATE,
    employee_id,
    salary,
    max_raise(employee_id) * v_real_percentage,
    p_percentage
FROM employees;
```

> *"Insertamos en raise_history el histórico de todos los empleados, registrando cuánto se va a aumentar a cada uno."*

---

## Paso 3: Actualizar Salarios

### UPDATE para aplicar el aumento

```sql
UPDATE employees 
SET salary = salary + (max_raise(employee_id) * v_real_percentage);
```

### Importante: Orden de operaciones

| Orden correcto | Orden incorrecto |
|----------------|------------------|
| 1. INSERT historial (salarios viejos) | 1. UPDATE salarios (pierdes los viejos) |
| 2. UPDATE salarios | 2. INSERT historial (salarios nuevos) |

> *"Primero registramos el histórico con los salarios viejos, luego aplicamos la actualización."*

---

## Paso 4: Commit y Mensaje de Confirmación

```sql
COMMIT;

-- Mostrar cuántos empleados fueron afectados
GET DIAGNOSTICS v_total_employees = ROW_COUNT;

RAISE NOTICE 'Se afectaron % empleados con un aumento del % por ciento', 
              v_total_employees, p_percentage;
```

### `GET DIAGNOSTICS` — Obtener información de la última operación

| Comando | Propósito |
|---------|-----------|
| `GET DIAGNOSTICS v_total = ROW_COUNT` | Número de filas afectadas por el último UPDATE/INSERT |

---

## Procedimiento Completo

```sql
CREATE OR REPLACE PROCEDURE control_raise(p_percentage NUMERIC)
LANGUAGE plpgsql AS $$
DECLARE
    v_real_percentage NUMERIC(8,2);
    v_total_employees INTEGER;
BEGIN
    -- Convertir porcentaje a decimal (5% → 0.05)
    v_real_percentage := p_percentage / 100;
    
    -- 1. Registrar histórico (con salarios VIEJOS)
    INSERT INTO raise_history (
        raise_date,
        employee_id,
        old_salary,
        raise_amount,
        percentage
    )
    SELECT 
        CURRENT_DATE,
        employee_id,
        salary,
        max_raise(employee_id) * v_real_percentage,
        p_percentage
    FROM employees;
    
    -- 2. Actualizar salarios
    UPDATE employees 
    SET salary = salary + (max_raise(employee_id) * v_real_percentage);
    
    -- 3. Confirmar transacción
    COMMIT;
    
    -- 4. Obtener y mostrar cantidad de afectados
    GET DIAGNOSTICS v_total_employees = ROW_COUNT;
    RAISE NOTICE 'Se afectaron % empleados con un aumento del % por ciento', 
                  v_total_employees, p_percentage;
                  
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error: %', SQLERRM;
        ROLLBACK;
END;
$$;
```

---

## Ejemplo de Ejecución

### Llamada al procedimiento

```sql
-- Aplicar aumento del 10%
CALL control_raise(10);
```

**Salida esperada:**

```
NOTICE: Se afectaron 40 empleados con un aumento del 10 por ciento
```

### Verificar resultados

```sql
-- Ver salarios actualizados
SELECT employee_id, salary FROM employees ORDER BY employee_id;

-- Ver histórico registrado
SELECT * FROM raise_history ORDER BY id DESC;
```

---

## Validación: Aumento Proporcional al Límite

### ¿Por qué no es aumento directo sobre el salario?

| Enfoque | Fórmula | Problema |
|---------|---------|----------|
| Directo | `salary * 1.10` | Puede superar el tope del puesto |
| Con límite | `salary + (max_raise * 0.10)` | Respeta el tope |

**Ejemplo:**

| Empleado | Salario | Max raise | Aumento 10% | Nuevo salario |
|----------|---------|-----------|-------------|---------------|
| A | 24,000 | 16,000 | 1,600 | 25,600 |
| B (tope alcanzado) | 60,000 | 0 | 0 | 60,000 |

> *"El aumento está basado en lo máximo que se le puede dar al empleado, no directamente sobre su salario actual."*

---

## Prevención: Evitar Múltiples Aplicaciones

### Problema

Si ejecutamos el procedimiento dos veces, se aplicará aumento dos veces.

### Solución: Validar si ya se aplicó aumento este mes

```sql
-- Verificar si ya se ejecutó el procedimiento en el mes actual
IF EXISTS (
    SELECT 1 FROM raise_history 
    WHERE EXTRACT(YEAR_MONTH FROM raise_date) = EXTRACT(YEAR_MONTH FROM CURRENT_DATE)
) THEN
    RAISE NOTICE 'Ya se aplicó un aumento este mes. No se ejecutará nuevamente.';
    RETURN;
END IF;
```

---

## Mejoras Adicionales

### 1. Limitar aumento al máximo posible

```sql
UPDATE employees 
SET salary = LEAST(
    salary + (max_raise(employee_id) * v_real_percentage),
    (SELECT max_salary FROM jobs WHERE job_id = employees.job_id)
);
```

### 2. Solo aumentar empleados con margen

```sql
UPDATE employees 
SET salary = salary + (max_raise(employee_id) * v_real_percentage)
WHERE max_raise(employee_id) > 0;
```

### 3. Registrar también el nuevo salario

```sql
ALTER TABLE raise_history ADD COLUMN new_salary NUMERIC(8,2);

INSERT INTO raise_history (..., new_salary)
SELECT 
    ...,
    salary + (max_raise(employee_id) * v_real_percentage)
FROM employees;
```

---

## Frases Clave del Instructor

> *"Insertamos en raise_history el histórico de todos los empleados, registrando cuánto se va a aumentar a cada uno."*

> *"Primero registramos el histórico con los salarios viejos, luego aplicamos la actualización."*

> *"El aumento está basado en lo máximo que se le puede dar al empleado, no directamente sobre su salario actual."*

> *"Cuando ustedes sepan hacer queries, les va a facilitar muchísimo su existencia."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Procedimiento** | `control_raise` (aplica aumento a todos los empleados) |
| **Parámetro** | `p_percentage` (ej. 5 para 5%) |
| **Historial** | `INSERT INTO raise_history` con salarios VIEJOS |
| **Actualización** | `UPDATE employees` calculando aumento con `max_raise()` |
| **Transacción** | `COMMIT` después de ambas operaciones |
| **Información** | `GET DIAGNOSTICS` para obtener filas afectadas |
| **Prevención** | Validar para no aplicar múltiples veces |

---

> **Tip Final del DBA Senior:**
>
> Este patrón (INSERT historial + UPDATE datos) es extremadamente común en sistemas empresariales.
>
> **Patrón estándar para operaciones con auditoría:**
>
> ```sql
> CREATE OR REPLACE PROCEDURE operation_with_audit(params)
> LANGUAGE plpgsql AS $$
> BEGIN
>     -- 1. Validaciones
>     -- 2. INSERT en tabla de auditoría (con estado "PENDING")
>     -- 3. Operación principal
>     -- 4. UPDATE auditoría (cambiar estado a "COMPLETED")
>     -- 5. COMMIT
> EXCEPTION
>     WHEN OTHERS THEN
>         -- Registrar error en auditoría
>         -- ROLLBACK
> END;
> $$;
> ```
>
> **Próxima clase:** Triggers — procedimientos que se ejecutan automáticamente al INSERT, UPDATE o DELETE. Todo lo que aprendimos aquí (variables, condiciones, excepciones) aplica directamente.