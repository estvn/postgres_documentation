# ROWTYPE — Manejo de Filas Completas en Funciones PL/pgSQL

**Objetivos:**

- Utilizar `ROWTYPE` para almacenar una fila completa de una tabla en una variable
- Acceder a columnas individuales usando la notación `variable.columna`
- Simplificar funciones que requieren múltiples columnas de una misma tabla
- Combinar `ROWTYPE` con `SELECT INTO` para cargar datos
- Construir mensajes de error detallados usando nombres de empleados

---

## El Problema: Múltiples Variables vs Una Variable ROWTYPE

### Con múltiples variables (clase anterior)

```sql
DECLARE
    employee_job_id INTEGER;
    current_salary NUMERIC(8,2);
    employee_name VARCHAR(100);
    -- ... más variables
```

### Con ROWTYPE (más limpio)

```sql
DECLARE
    emp_record employees%ROWTYPE;  -- Una variable contiene toda la fila
```

> *"Rowtype es una forma fácil de verlo: ustedes tienen la información de toda esa línea. Es conveniente cuando quieren tener más información del registro y en vez de crear 8, 10 variables, tienen solo 1."*

---

## Sintaxis de ROWTYPE

### Declaración

```sql
variable_name table_name%ROWTYPE;
```

### Ejemplos

```sql
DECLARE
    emp_record employees%ROWTYPE;
    job_record jobs%ROWTYPE;
    dept_record departments%ROWTYPE;
```

### Acceso a columnas

```sql
emp_record.employee_id
emp_record.first_name
emp_record.salary
emp_record.job_id
```

---

## Implementación de max_raise_2 con ROWTYPE

### Código completo

```sql
CREATE OR REPLACE FUNCTION max_raise_2(emp_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    emp_record employees%ROWTYPE;
    job_record jobs%ROWTYPE;
    possible_raise NUMERIC(8,2);
BEGIN
    -- Obtener toda la fila del empleado
    SELECT * INTO emp_record
    FROM employees
    WHERE employee_id = emp_id;
    
    -- Verificar si el empleado existe
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Empleado % no encontrado', emp_id;
    END IF;
    
    -- Obtener toda la fila del puesto
    SELECT * INTO job_record
    FROM jobs
    WHERE job_id = emp_record.job_id;
    
    -- Calcular posible aumento
    possible_raise := job_record.max_salary - emp_record.salary;
    
    -- Si es negativo, retornar 0
    IF possible_raise < 0 THEN
        possible_raise := 0;
    END IF;
    
    RETURN possible_raise;
END;
$$ LANGUAGE plpgsql;
```

---

## Ventajas de ROWTYPE

| Con múltiples variables | Con ROWTYPE |
|------------------------|-------------|
| `employee_job_id INTEGER` | `emp_record employees%ROWTYPE` |
| `current_salary NUMERIC` | `emp_record.salary` |
| `employee_name VARCHAR` | `emp_record.first_name` |
| `hire_date DATE` | `emp_record.hire_date` |
| 10 declaraciones | 1 declaración |

> *"Ustedes pueden acceder a la columna job_id mediante emp_record.job_id, porque eso es lo que tiene la línea del empleado."*

---

## SELECT INTO con ROWTYPE

### Cargar toda la fila

```sql
SELECT * INTO emp_record
FROM employees
WHERE employee_id = emp_id;
```

### Acceder a columnas específicas

```sql
-- En lugar de:
SELECT job_id INTO employee_job_id FROM employees WHERE employee_id = emp_id;

-- Con ROWTYPE:
emp_record.job_id  -- ya está disponible
```

---

## Verificación de Existencia con `FOUND`

### Variable especial `FOUND`

Después de un `SELECT INTO`, PostgreSQL establece `FOUND`:

| Resultado | `FOUND` |
|-----------|---------|
| Se encontró al menos una fila | `TRUE` |
| No se encontraron filas | `FALSE` |

### Uso práctico

```sql
SELECT * INTO emp_record FROM employees WHERE employee_id = emp_id;

IF NOT FOUND THEN
    RAISE EXCEPTION 'Empleado % no encontrado', emp_id;
END IF;
```

---

## Construyendo Mensajes de Error Detallados

### Con ROWTYPE, podemos acceder a cualquier columna

```sql
IF possible_raise < 0 THEN
    RAISE EXCEPTION 'Empleado % (ID: %) tiene salario mayor al máximo del puesto',
                    emp_record.first_name, emp_record.employee_id;
END IF;
```

**Resultado:**
```
ERROR: Empleado William (ID: 206) tiene salario mayor al máximo del puesto
```

> *"Ahora tenemos un mensaje bonito con el nombre del empleado."*

---

## Comparativa: Antes vs Después con ROWTYPE

### Antes (múltiples variables)

```sql
DECLARE
    employee_job_id INTEGER;
    current_salary NUMERIC(8,2);
    job_max_salary NUMERIC(8,2);
    possible_raise NUMERIC(8,2);
BEGIN
    SELECT job_id, salary INTO employee_job_id, current_salary
    FROM employees WHERE employee_id = emp_id;
    
    SELECT max_salary INTO job_max_salary
    FROM jobs WHERE job_id = employee_job_id;
    
    possible_raise := job_max_salary - current_salary;
```

### Después (con ROWTYPE)

```sql
DECLARE
    emp_record employees%ROWTYPE;
    job_record jobs%ROWTYPE;
    possible_raise NUMERIC(8,2);
BEGIN
    SELECT * INTO emp_record FROM employees WHERE employee_id = emp_id;
    SELECT * INTO job_record FROM jobs WHERE job_id = emp_record.job_id;
    
    possible_raise := job_record.max_salary - emp_record.salary;
```

---

## Limitaciones de ROWTYPE

| Limitación | Explicación | Solución |
|------------|-------------|----------|
| **Solo una tabla** | `%ROWTYPE` solo para una tabla específica | Crear `TYPE` personalizado |
| **Todas las columnas** | Incluye todas las columnas de la tabla | Puede ser ineficiente si solo necesitas 2 columnas |
| **No funciona con JOINs** | No puedes hacer `SELECT * FROM emp JOIN dept INTO ...` | Usar variables individuales o `RECORD` |

---

## Función Completa con Mensaje Detallado

```sql
CREATE OR REPLACE FUNCTION max_raise_2(emp_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    emp_record employees%ROWTYPE;
    job_record jobs%ROWTYPE;
    possible_raise NUMERIC(8,2);
BEGIN
    -- Cargar datos del empleado
    SELECT * INTO emp_record
    FROM employees
    WHERE employee_id = emp_id;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Empleado con ID % no existe', emp_id;
    END IF;
    
    -- Cargar datos del puesto
    SELECT * INTO job_record
    FROM jobs
    WHERE job_id = emp_record.job_id;
    
    -- Calcular aumento posible
    possible_raise := job_record.max_salary - emp_record.salary;
    
    -- Validar y retornar
    IF possible_raise < 0 THEN
        RAISE EXCEPTION 'Empleado % (ID: %) ya supera el máximo salarial de su puesto (Actual: %, Máx: %)',
                        emp_record.first_name, emp_record.employee_id,
                        emp_record.salary, job_record.max_salary;
    END IF;
    
    RETURN possible_raise;
END;
$$ LANGUAGE plpgsql;
```

---

## Frases Clave del Instructor

> *"Rowtype es una forma fácil: ustedes tienen la información de toda esa línea. Es conveniente cuando quieren tener más información del registro."*

> *"En vez de crear 8, 10 variables, tenemos solo 1."*

> *"Ustedes pueden acceder a la columna job_id mediante emp_record.job_id, porque eso es lo que tiene la línea del empleado."*

> *"Ahora tenemos un mensaje bonito con el nombre del empleado."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **ROWTYPE** | Variable que almacena una fila completa de una tabla |
| **Declaración** | `variable table_name%ROWTYPE` |
| **Acceso a columnas** | `variable.column_name` |
| **SELECT INTO** | `SELECT * INTO variable FROM table WHERE ...` |
| **Verificación** | `IF NOT FOUND THEN ...` |
| **Ventaja** | Una variable en lugar de múltiples |
| **Próxima clase** | Procedimientos almacenados y triggers |

---

> **Tip Final del DBA Senior:**
>
> `ROWTYPE` es una de las características más útiles de PL/pgSQL. La uso constantemente en funciones que necesitan acceder a múltiples columnas de una tabla.
>
> **Variantes útiles de ROWTYPE:**
>
> ```sql
> -- ROWTYPE de una tabla existente
> DECLARE emp_record employees%ROWTYPE;
> 
> -- ROWTYPE de una vista (también funciona)
> DECLARE active_emp_record active_employees%ROWTYPE;
> 
> -- CURSOR ROWTYPE (cuando haces un cursor)
> DECLARE cur CURSOR FOR SELECT * FROM employees;
> DECLARE emp_record cur%ROWTYPE;
> 
> -- Record genérico (para JOINs y resultados dinámicos)
> DECLARE row_record RECORD;
> ```
>
> **Comparativa de enfoques:**
>
> | Necesitas | Mejor opción |
> |-----------|--------------|
> | 1-2 columnas | Variables individuales |
> | 3+ columnas de una tabla | `ROWTYPE` |
> | JOIN de múltiples tablas | `RECORD` o tipos personalizados |
> | Reutilización en múltiples funciones | `CREATE TYPE` personalizado |
>
> **Próxima clase:** Procedimientos almacenados (similares a funciones, pero sin retorno obligatorio) y triggers (procedimientos que se ejecutan automáticamente al insertar, actualizar o eliminar).