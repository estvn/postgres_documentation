# Procedimientos Almacenados — Actualización de Salarios y Registro Histórico

**Objetivos:**

- Crear un procedimiento almacenado que realice múltiples operaciones (UPDATE e INSERT)
- Utilizar funciones existentes dentro de procedimientos (ej. `max_raise`)
- Calcular valores dinámicos (aumento porcentual, nuevos salarios)
- Registrar auditoría en una tabla de historial
- Comprender la importancia de las transacciones (`COMMIT`/`ROLLBACK`)

---

## Contexto: Tablas Involucradas

### Tabla `employees` (existente)

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `employee_id` | INTEGER | PK |
| `first_name` | VARCHAR | Nombre |
| `salary` | NUMERIC(8,2) | Salario actual |
| `job_id` | INTEGER | Referencia a puesto |

### Tabla `raise_history` (a crear)

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id` | SERIAL | PK |
| `raise_date` | DATE | Fecha del aumento |
| `employee_id` | INTEGER | Empleado que recibió aumento |
| `old_salary` | NUMERIC(8,2) | Salario antes del aumento |
| `raise_amount` | NUMERIC(8,2) | Cantidad del aumento |
| `percentage` | NUMERIC(5,2) | Porcentaje aplicado |

---

## Función Auxiliar: `max_raise`

### Propósito

Calcular el aumento máximo posible para un empleado (hasta el tope de su puesto).

```sql
-- Función ya creada en sección anterior
CREATE OR REPLACE FUNCTION max_raise(emp_id INTEGER)
RETURNS NUMERIC(8,2) AS $$
DECLARE
    possible_raise NUMERIC(8,2);
    -- ... lógica
BEGIN
    -- Retorna cuánto puede aumentar (0 si ya está en el tope)
    RETURN possible_raise;
END;
$$ LANGUAGE plpgsql;
```

---

## El Procedimiento de Aumento Salarial

### Objetivo

1. Calcular el aumento aplicable (porcentaje del `max_raise`)
2. Actualizar el salario en `employees`
3. Registrar la operación en `raise_history`

### Código completo

```sql
CREATE OR REPLACE PROCEDURE apply_raise(
    p_employee_id INTEGER,
    p_percentage NUMERIC(5,2)  -- Ej: 5.0 = 5%
)
LANGUAGE plpgsql AS $$
DECLARE
    v_current_salary NUMERIC(8,2);
    v_max_possible_raise NUMERIC(8,2);
    v_raise_amount NUMERIC(8,2);
    v_new_salary NUMERIC(8,2);
BEGIN
    -- 1. Obtener salario actual
    SELECT salary INTO v_current_salary
    FROM employees
    WHERE employee_id = p_employee_id;
    
    -- 2. Calcular aumento máximo posible
    v_max_possible_raise := max_raise(p_employee_id);
    
    -- 3. Calcular aumento a aplicar (porcentaje del máximo posible)
    v_raise_amount := v_max_possible_raise * (p_percentage / 100);
    
    -- 4. Calcular nuevo salario
    v_new_salary := v_current_salary + v_raise_amount;
    
    -- 5. Validaciones de negocio
    IF v_raise_amount <= 0 THEN
        RAISE NOTICE 'Empleado % ya alcanzó el tope salarial. Sin aumento.', p_employee_id;
        RETURN;
    END IF;
    
    -- 6. Actualizar salario del empleado
    UPDATE employees 
    SET salary = v_new_salary
    WHERE employee_id = p_employee_id;
    
    -- 7. Registrar en historial
    INSERT INTO raise_history (
        raise_date,
        employee_id,
        old_salary,
        raise_amount,
        percentage
    ) VALUES (
        CURRENT_DATE,
        p_employee_id,
        v_current_salary,
        v_raise_amount,
        p_percentage
    );
    
    -- 8. Confirmar transacción
    COMMIT;
    
    RAISE NOTICE 'Aumento aplicado a empleado %. Nuevo salario: %', 
                  p_employee_id, v_new_salary;
                  
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error: %', SQLERRM;
        ROLLBACK;
END;
$$;
```

---

## Explicación Paso a Paso

### Paso 1: Declaración de variables

```sql
DECLARE
    v_current_salary NUMERIC(8,2);
    v_max_possible_raise NUMERIC(8,2);
    v_raise_amount NUMERIC(8,2);
    v_new_salary NUMERIC(8,2);
```

Las variables con prefijo `v_` (variable) son locales al procedimiento.

### Paso 2: Obtener salario actual

```sql
SELECT salary INTO v_current_salary
FROM employees
WHERE employee_id = p_employee_id;
```

### Paso 3: Calcular aumento máximo posible

```sql
v_max_possible_raise := max_raise(p_employee_id);
```

Reutilizamos la función creada anteriormente.

### Paso 4: Calcular aumento a aplicar

```sql
v_raise_amount := v_max_possible_raise * (p_percentage / 100);
```

Si `p_percentage = 5` y `v_max_possible_raise = 16000` → `v_raise_amount = 800`

### Paso 5: Validación

```sql
IF v_raise_amount <= 0 THEN
    RAISE NOTICE 'Empleado % ya alcanzó el tope salarial', p_employee_id;
    RETURN;  -- Salir sin hacer cambios
END IF;
```

### Paso 6: Actualizar empleado

```sql
UPDATE employees 
SET salary = v_new_salary
WHERE employee_id = p_employee_id;
```

### Paso 7: Registrar historial

```sql
INSERT INTO raise_history (
    raise_date, employee_id, old_salary, raise_amount, percentage
) VALUES (
    CURRENT_DATE, p_employee_id, v_current_salary, v_raise_amount, p_percentage
);
```

### Paso 8: Transacción

```sql
COMMIT;  -- Confirmar todos los cambios
```

---

## Ejemplo de Uso

### Probar el procedimiento

```sql
-- Ver salario actual del empleado 100
SELECT employee_id, salary FROM employees WHERE employee_id = 100;

-- Aplicar aumento del 5%
CALL apply_raise(100, 5.0);

-- Verificar nuevo salario
SELECT employee_id, salary FROM employees WHERE employee_id = 100;

-- Verificar historial
SELECT * FROM raise_history WHERE employee_id = 100;
```

### Simulación con números

| Empleado | Salario actual | Max raise | Aumento 5% | Nuevo salario |
|----------|----------------|-----------|------------|---------------|
| 100 | 24,000 | 16,000 | 800 | 24,800 |
| 200 | 60,000 | 0 | 0 | 60,000 (sin cambio) |

---

## ¿Por Qué Usar un Procedimiento?

### Ventajas sobre hacerlo manualmente

| Manual | Con procedimiento |
|--------|-------------------|
| Hacer SELECT, calcular, UPDATE, INSERT | Una sola llamada `CALL` |
| Riesgo de olvidar el historial | El historial se registra automáticamente |
| La lógica puede cambiar entre aplicaciones | Lógica centralizada |
| Sin control transaccional | Transacción garantizada |

> *"Si al día de mañana queremos hacer otro aumento, o queremos hacer algún rollback, o puede que se me olvidara grabar el histórico. Por eso se prefiere usar un procedimiento almacenado."*

---

## Mejoras Posibles

### 1. Limitar el aumento al máximo posible

```sql
-- No permitir que el porcentaje supere el 100% del max_raise
IF v_raise_amount > v_max_possible_raise THEN
    v_raise_amount := v_max_possible_raise;
    RAISE NOTICE 'Aumento limitado al máximo permitido';
END IF;
```

### 2. Verificar que el empleado existe

```sql
IF NOT FOUND THEN
    RAISE EXCEPTION 'Empleado % no existe', p_employee_id;
END IF;
```

### 3. Registrar también el nuevo salario en historial

```sql
ALTER TABLE raise_history ADD COLUMN new_salary NUMERIC(8,2);
```

---

## Estructura de la Tabla de Historial

```sql
CREATE TABLE raise_history (
    id SERIAL PRIMARY KEY,
    raise_date DATE NOT NULL,
    employee_id INTEGER NOT NULL,
    old_salary NUMERIC(8,2) NOT NULL,
    raise_amount NUMERIC(8,2) NOT NULL,
    percentage NUMERIC(5,2) NOT NULL
);
```

---

## Frases Clave del Instructor

> *"Si al día de mañana queremos hacer otro aumento, o queremos hacer algún rollback, o puede que se me olvidara grabar el histórico. Por eso se prefiere usar un procedimiento almacenado."*

> *"Después ustedes en su aplicación simplemente van a llamar al procedimiento almacenado y ya. Es fácil de actualizar y usar."*

> *"Queremos hacer dos cosas a la vez con el procedimiento almacenado: actualizar empleados y crear histórico."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Procedimiento** | `apply_raise` (aplica aumento porcentual) |
| **Operaciones** | `UPDATE employees` + `INSERT INTO raise_history` |
| **Función auxiliar** | `max_raise` (calcula límite) |
| **Transacción** | `COMMIT` o `ROLLBACK` según éxito |
| **Validación** | Verificar que el aumento sea positivo |
| **Depuración** | `RAISE NOTICE` para seguimiento |
| **Próxima clase** | Triggers (procedimientos automáticos) |

---

> **Tip Final del DBA Senior:**
>
> La combinación de funciones para cálculos + procedimientos para acciones + tablas de historial para auditoría es un patrón muy poderoso.
>
> **Patrón recomendado para operaciones críticas:**
>
> ```sql
> CREATE OR REPLACE PROCEDURE critical_operation(params)
> LANGUAGE plpgsql AS $$
> BEGIN
>     -- 1. Validaciones (usando funciones auxiliares)
>     -- 2. Backup del estado actual (historial)
>     -- 3. Operación principal (UPDATE/INSERT/DELETE)
>     -- 4. Registrar operación (log)
>     -- 5. COMMIT
> EXCEPTION
>     WHEN OTHERS THEN
>         -- 6. Registrar error
>         -- 7. ROLLBACK
>         RAISE;
> END;
> $$;
> ```
>
> **Próxima clase:** Triggers — procedimientos que se ejecutan automáticamente al insertar, actualizar o eliminar datos.