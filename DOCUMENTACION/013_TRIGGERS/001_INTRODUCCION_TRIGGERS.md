# Sección 16: Triggers (Disparadores) — Introducción y Fundamentos

**Objetivos:**

- Comprender qué son los triggers y para qué sirven
- Diferenciar entre eventos que disparan un trigger (INSERT, UPDATE, DELETE)
- Identificar los momentos de ejecución (BEFORE vs AFTER)
- Conocer las variables especiales `OLD` y `NEW`
- Visualizar casos de uso prácticos (auditoría, logging, validaciones)

---

## ¿Qué es un Trigger?

### Definición

> *"Un trigger o disparador es un objeto que está pendiente de los sucesos de una tabla. Cuando algo sucede con un registro, la base de datos ejecuta automáticamente una función."*

### Analogía

| Concepto | Analogía |
|----------|----------|
| **Trigger** | Un sensor que reacciona cuando algo ocurre |
| **Evento** | La acción que activa el sensor (INSERT, UPDATE, DELETE) |
| **Función del trigger** | Lo que hace el sensor al activarse |

> *"También hay personas que los conocen como observables. Están pendientes de sucesos de una tabla específicamente."*

---

## Eventos que Activan un Trigger

### Eventos principales

| Evento | Descripción | Ejemplo de uso |
|--------|-------------|----------------|
| `INSERT` | Se inserta una nueva fila | Registrar fecha de creación |
| `UPDATE` | Se actualiza una fila existente | Auditar cambios, validar datos |
| `DELETE` | Se elimina una fila | Registrar eliminación (soft delete) |
| `TRUNCATE` | Se vacía la tabla | Prevenir borrados masivos |

### Ejemplo conceptual

```sql
-- Disparar cuando algo sucede con la tabla
AFTER INSERT ON usuarios ...  -- Después de insertar
BEFORE UPDATE ON usuarios ... -- Antes de actualizar
AFTER DELETE ON usuarios ...  -- Después de eliminar
```

---

## Momentos de Ejecución: BEFORE vs AFTER

### BEFORE (antes del evento)

| Característica | Explicación |
|----------------|-------------|
| **Cuándo ocurre** | Antes de que la operación se ejecute |
| **Puede modificar datos** | ✅ Sí (puede cambiar `NEW`) |
| **Puede evitar la operación** | ✅ Sí (lanzar excepción) |
| **Uso típico** | Validaciones, asignar valores por defecto |

### AFTER (después del evento)

| Característica | Explicación |
|----------------|-------------|
| **Cuándo ocurre** | Después de que la operación se ejecutó |
| **Puede modificar datos** | ❌ No (la operación ya ocurrió) |
| **Puede evitar la operación** | ❌ No |
| **Uso típico** | Logging, auditoría, notificaciones |

### Resumen visual

```
┌─────────────────────────────────────────────────────────────┐
│                     OPERACIÓN                               │
│                                                             │
│  BEFORE Trigger ──► Operación en BD ──► AFTER Trigger      │
│  (validar,        (INSERT/UPDATE/    (registrar log,       │
│   modificar NEW)   DELETE)            notificar)           │
└─────────────────────────────────────────────────────────────┘
```

---

## Variables Especiales: OLD y NEW

### ¿Qué son?

| Variable | Contenido | Disponible en |
|----------|-----------|---------------|
| `OLD` | Valores del registro ANTES de la operación | UPDATE y DELETE |
| `NEW` | Valores del registro DESPUÉS de la operación | INSERT y UPDATE |

### Uso por tipo de operación

| Operación | `OLD` | `NEW` |
|-----------|-------|-------|
| `INSERT` | ❌ No existe | ✅ Nuevos valores |
| `UPDATE` | ✅ Valores anteriores | ✅ Nuevos valores |
| `DELETE` | ✅ Valores que se eliminan | ❌ No existe |

### Ejemplo conceptual

```sql
-- En un trigger BEFORE UPDATE
IF OLD.salary <> NEW.salary THEN
    -- El salario cambió, registrar auditoría
    INSERT INTO salary_log (employee_id, old_salary, new_salary, change_date)
    VALUES (NEW.id, OLD.salary, NEW.salary, CURRENT_DATE);
END IF;
```

---

## Estructura de un Trigger

### Componentes

```sql
-- Paso 1: Crear la función que ejecuta el trigger
CREATE OR REPLACE FUNCTION nombre_funcion_trigger()
RETURNS TRIGGER AS $$
BEGIN
    -- Lógica del trigger
    RETURN NEW;  -- o RETURN OLD, o RETURN NULL
END;
$$ LANGUAGE plpgsql;

-- Paso 2: Asociar la función a una tabla y evento
CREATE TRIGGER nombre_trigger
    BEFORE INSERT OR UPDATE ON nombre_tabla
    FOR EACH ROW
    EXECUTE FUNCTION nombre_funcion_trigger();
```

### Desglose de `CREATE TRIGGER`

| Componente | Significado |
|------------|-------------|
| `BEFORE` / `AFTER` | Momento de ejecución |
| `INSERT` / `UPDATE` / `DELETE` | Evento que dispara |
| `ON nombre_tabla` | Tabla monitoreada |
| `FOR EACH ROW` | Ejecutar por cada fila afectada |
| `EXECUTE FUNCTION` | Función a ejecutar |

---

## Caso de Uso Práctico: Login History

### Escenario del instructor

> *"Cuando se actualiza la última fecha de ingreso de un usuario, vamos a crear una tabla donde almacenaremos todos los login exitosos."*

### Tabla de usuarios

```sql
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE,
    last_login TIMESTAMP
);
```

### Tabla de historial de login

```sql
CREATE TABLE login_history (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(user_id),
    login_time TIMESTAMP DEFAULT NOW(),
    ip_address VARCHAR(45)
);
```

### Trigger que registra login exitoso (AFTER UPDATE)

```sql
-- Paso 1: Función del trigger
CREATE OR REPLACE FUNCTION log_successful_login()
RETURNS TRIGGER AS $$
BEGIN
    -- Solo registrar si last_login cambió
    IF OLD.last_login IS DISTINCT FROM NEW.last_login THEN
        INSERT INTO login_history (user_id, login_time)
        VALUES (NEW.user_id, NEW.last_login);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Paso 2: Crear el trigger
CREATE TRIGGER after_login_update
    AFTER UPDATE OF last_login ON users
    FOR EACH ROW
    EXECUTE FUNCTION log_successful_login();
```

---

## Caso de Uso: Validación con BEFORE Trigger

### Ejemplo: No permitir salarios negativos

```sql
CREATE OR REPLACE FUNCTION validate_salary()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.salary < 0 THEN
        RAISE EXCEPTION 'El salario no puede ser negativo. Valor ingresado: %', NEW.salary;
    END IF;
    
    IF NEW.salary > 1000000 THEN
        RAISE EXCEPTION 'El salario excede el límite permitido. Consulta a RRHH.';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER salary_check
    BEFORE INSERT OR UPDATE OF salary ON employees
    FOR EACH ROW
    EXECUTE FUNCTION validate_salary();
```

---

## Caso de Uso: Auditoría de Cambios

### Tabla de auditoría

```sql
CREATE TABLE employees_audit (
    id SERIAL PRIMARY KEY,
    employee_id INTEGER,
    field_name VARCHAR(50),
    old_value TEXT,
    new_value TEXT,
    change_date TIMESTAMP DEFAULT NOW(),
    changed_by VARCHAR(50) DEFAULT CURRENT_USER
);
```

### Trigger de auditoría

```sql
CREATE OR REPLACE FUNCTION audit_employee_changes()
RETURNS TRIGGER AS $$
BEGIN
    -- Auditar cambio de salario
    IF OLD.salary IS DISTINCT FROM NEW.salary THEN
        INSERT INTO employees_audit (employee_id, field_name, old_value, new_value)
        VALUES (NEW.employee_id, 'salary', OLD.salary::TEXT, NEW.salary::TEXT);
    END IF;
    
    -- Auditar cambio de departamento
    IF OLD.department_id IS DISTINCT FROM NEW.department_id THEN
        INSERT INTO employees_audit (employee_id, field_name, old_value, new_value)
        VALUES (NEW.employee_id, 'department_id', OLD.department_id::TEXT, NEW.department_id::TEXT);
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER audit_employees
    AFTER UPDATE ON employees
    FOR EACH ROW
    EXECUTE FUNCTION audit_employee_changes();
```

---

## Condiciones Adicionales con `WHEN`

### Filtrar cuándo se ejecuta el trigger

```sql
CREATE TRIGGER log_salary_increase
    AFTER UPDATE OF salary ON employees
    FOR EACH ROW
    WHEN (OLD.salary IS DISTINCT FROM NEW.salary AND NEW.salary > OLD.salary)
    EXECUTE FUNCTION log_salary_increase();
```

> *"Puedes especificar con WHEN, cuando algo sucede, cuando el campo anterior era tal y diferente al nuevo, entonces hay que disparar el trigger."*

---

## Buenas Prácticas con Triggers

| Práctica | ¿Por qué? |
|----------|-----------|
| **Mantener triggers simples** | Un trigger debe hacer una cosa bien |
| **Evitar lógica pesada** | Los triggers afectan rendimiento de escritura |
| **Documentar el propósito** | Otros desarrolladores deben entenderlo |
| **Cuidado con recursión** | Trigger que modifica la misma tabla puede llamarse a sí mismo |
| **Usar `IS DISTINCT FROM`** | Maneja correctamente NULLs en comparaciones |

### Comparación segura con NULLs

```sql
-- ❌ Puede fallar si alguno es NULL
IF OLD.salary <> NEW.salary THEN

-- ✅ Maneja correctamente NULLs
IF OLD.salary IS DISTINCT FROM NEW.salary THEN
```

---

## Frases Clave del Instructor

> *"Un trigger es un objeto que está pendiente de los sucesos de una tabla. Cuando algo sucede con un registro, la base de datos ejecuta automáticamente una función."*

> *"Puedes definir antes de que se inserte, después de que se inserte, antes de que se actualice, después de que se elimine."*

> *"OLD y NEW te dan cómo estaba el registro antes y cómo queda después de la modificación."*

> *"Esto es sumamente útil para determinar o grabar logs o ver cómo estaba la data para compararla antes y después."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Trigger** | Procedimiento que se ejecuta automáticamente al ocurrir un evento |
| **Eventos** | INSERT, UPDATE, DELETE, TRUNCATE |
| **Momentos** | BEFORE (antes) / AFTER (después) |
| **OLD** | Valores antes de la operación (UPDATE/DELETE) |
| **NEW** | Valores después de la operación (INSERT/UPDATE) |
| **FOR EACH ROW** | Ejecutar por cada fila afectada |
| **Casos de uso** | Auditoría, logging, validaciones, sincronización |
| **Próxima clase** | Creación práctica de triggers para login history |

---

> **Tip Final del DBA Senior:**
>
> Los triggers son una herramienta poderosa pero con responsabilidad. Úsalos cuando la lógica **debe** ejecutarse siempre, sin importar cómo se modifiquen los datos.
>
> **Cuándo usar triggers:**
>
> | Escenario | ¿Trigger? |
> |-----------|-----------|
> | Auditar cambios en una tabla crítica | ✅ Sí |
> | Mantener una columna `updated_at` actualizada | ✅ Sí |
> | Validaciones complejas que no pueden ser CHECK | ✅ Sí |
> | Cache/denormalización (ej. contar comentarios) | ⚠️ Con cuidado |
> | Notificaciones a sistemas externos | ⚠️ Considerar alternativa |
>
> **Precaución con la recursión:**
> ```sql
> -- ❌ Esto puede causar recursión infinita
> CREATE TRIGGER update_timestamp
>     BEFORE UPDATE ON employees
>     FOR EACH ROW
>     EXECUTE FUNCTION update_timestamp();
>     
> -- Si update_timestamp() actualiza la misma tabla, se llama a sí mismo
> ```
>
> **Próxima clase:** Creación práctica de triggers para login exitoso y login fallido.