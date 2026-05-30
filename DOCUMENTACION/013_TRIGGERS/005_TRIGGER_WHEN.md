# Triggers con Condición WHEN — Disparo Selectivo por Cambio de Columna

**Objetivos:**

- Implementar la cláusula `WHEN` en triggers para filtrar cuándo se ejecutan
- Utilizar `OLD.columna IS DISTINCT FROM NEW.columna` para detectar cambios reales
- Evitar que el trigger se dispare en actualizaciones irrelevantes (cambio de nombre, email, etc.)
- Comprender la sintaxis completa de `CREATE TRIGGER` con condiciones
- Aplicar la condición específica para `last_login`

---

## El Problema: Trigger Disparado por Cualquier Actualización

### Situación actual

El trigger se dispara **cada vez** que se actualiza la tabla `user`, sin importar qué columna cambió.

| Actualización | ¿Dispara trigger? (antes) | ¿Debe disparar? |
|---------------|--------------------------|-----------------|
| Cambio de `last_login` (login exitoso) | ✅ Sí | ✅ Sí |
| Cambio de `username` | ✅ Sí | ❌ No |
| Cambio de `password_hash` | ✅ Sí | ❌ No |

> *"Si cambio el nombre o el correo o cualquier otra cosa, no quiero que se active mi trigger. Únicamente cuando last_login cambia."*

---

## Solución: Cláusula `WHEN` en el Trigger

### Sintaxis con condición

```sql
CREATE TRIGGER nombre_trigger
    AFTER UPDATE ON nombre_tabla
    FOR EACH ROW
    WHEN (OLD.columna IS DISTINCT FROM NEW.columna)
    EXECUTE FUNCTION nombre_funcion();
```

### Trigger específico para last_login

```sql
CREATE TRIGGER trigger_create_session
    AFTER UPDATE ON "user"
    FOR EACH ROW
    WHEN (OLD.last_login IS DISTINCT FROM NEW.last_login)
    EXECUTE FUNCTION create_session_log();
```

---

## ¿Por qué `IS DISTINCT FROM` en lugar de `<>`?

### Comparación de operadores

| Operador | `5 <> 5` | `5 <> 6` | `NULL <> 5` | `NULL <> NULL` |
|----------|----------|----------|-------------|----------------|
| `<>` / `!=` | `FALSE` | `TRUE` | `NULL` (no es true) | `NULL` |
| `IS DISTINCT FROM` | `FALSE` | `TRUE` | `TRUE` | `FALSE` |

### Problema con `<>`

```sql
-- ❌ Si OLD.last_login es NULL y NEW.last_login es valor, esto no funciona
WHEN (OLD.last_login <> NEW.last_login)

-- ✅ Funciona correctamente con NULLs
WHEN (OLD.last_login IS DISTINCT FROM NEW.last_login)
```

> *"La documentación oficial usa `OLD.balance IS DISTINCT FROM NEW.balance`. Esto debería funcionarnos."*

---

## Eliminar y Recrear el Trigger con Condición

### Paso 1: Eliminar trigger existente

```sql
DROP TRIGGER IF EXISTS trigger_create_session ON "user";
```

### Paso 2: Crear nuevo trigger con condición

```sql
CREATE TRIGGER trigger_create_session
    AFTER UPDATE ON "user"
    FOR EACH ROW
    WHEN (OLD.last_login IS DISTINCT FROM NEW.last_login)
    EXECUTE FUNCTION create_session_log();
```

---

## Verificación del Comportamiento

### Prueba 1: Login exitoso (cambia last_login)

```sql
CALL user_login('Fernando', '123456');
```

**Resultado esperado:**

| ¿Dispara trigger? | ¿Crea registro en session? |
|------------------|---------------------------|
| ✅ Sí | ✅ Sí (nuevo registro) |

### Prueba 2: Cambio de username (no cambia last_login)

```sql
UPDATE "user" SET username = 'Fernando2' WHERE user_id = 2;
```

**Resultado esperado:**

| ¿Dispara trigger? | ¿Crea registro en session? |
|------------------|---------------------------|
| ❌ No | ❌ No |

### Prueba 3: Múltiples columnas, last_login igual

```sql
UPDATE "user" 
SET username = 'Fernando3', last_login = last_login 
WHERE user_id = 2;
```

**Resultado esperado:** No se dispara (last_login no cambió)

---

## Opciones Adicionales con WHEN

### Detectar cambio en cualquier columna

```sql
WHEN (OLD.* IS DISTINCT FROM NEW.*)
```

### Detectar cambio en múltiples columnas específicas

```sql
WHEN (OLD.last_login IS DISTINCT FROM NEW.last_login 
   OR OLD.password_hash IS DISTINCT FROM NEW.password_hash)
```

### Combinar con AND

```sql
WHEN (OLD.last_login IS DISTINCT FROM NEW.last_login 
  AND NEW.last_login IS NOT NULL)
```

### Con condición adicional de tiempo

```sql
WHEN (OLD.last_login IS DISTINCT FROM NEW.last_login 
  AND NEW.last_login > CURRENT_DATE - INTERVAL '1 day')
```

---

## Función del Trigger (Mantenida Simple)

La función no necesita cambios, ya que la condición `WHEN` filtra antes de ejecutarla:

```sql
CREATE OR REPLACE FUNCTION create_session_log()
RETURNS TRIGGER AS $$
BEGIN
    -- Ya sabemos que last_login cambió (gracias a WHEN)
    INSERT INTO session (user_login_id, login_time)
    VALUES (NEW.user_id, NOW());
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
```

---

## Resumen de Sintaxis CREATE TRIGGER

### Componentes completos

```sql
CREATE [ OR REPLACE ] TRIGGER nombre
    { BEFORE | AFTER | INSTEAD OF }
    { INSERT | UPDATE [ OF column_name [, ...] ] | DELETE }
    ON nombre_tabla
    [ FOR [ EACH ] { ROW | STATEMENT } ]
    [ WHEN ( condition ) ]
    EXECUTE { FUNCTION | PROCEDURE } nombre_funcion ( arguments );
```

### Ejemplo con especificación de columnas (PostgreSQL 11+)

```sql
-- Alternativa: especificar columnas directamente
CREATE TRIGGER trigger_create_session
    AFTER UPDATE OF last_login ON "user"
    FOR EACH ROW
    EXECUTE FUNCTION create_session_log();
```

**Ventaja:** No necesita `WHEN` (más limpio)
**Desventaja:** Solo funciona en PostgreSQL 11+

---

## Verificación de Triggers Existentes

```sql
-- Ver todos los triggers de la base de datos
SELECT 
    tgname AS trigger_name,
    tgrelid::regclass AS table_name,
    tgtype,
    tgisconstraint
FROM pg_trigger
WHERE tgisinternal = false;

-- Ver triggers de una tabla específica
SELECT * FROM information_schema.triggers 
WHERE event_object_table = 'user';
```

---

## Frases Clave del Instructor

> *"Si cambio el nombre o el correo o cualquier otra cosa, no quiero que se active mi trigger. Únicamente cuando last_login cambia."*

> *"La documentación oficial tiene un ejemplo similar: `OLD.balance IS DISTINCT FROM NEW.balance`. Esto debería funcionarnos."*

> *"Ya no tenemos el registro 6 porque la condición del trigger no se cumplió."*

> *"Ustedes ya son libres de hacer, deshacer, jugar, probar y hacer todo lo que deseen con sus triggers."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Problema** | Trigger se disparaba con cualquier UPDATE |
| **Solución** | Cláusula `WHEN` en `CREATE TRIGGER` |
| **Condición** | `(OLD.last_login IS DISTINCT FROM NEW.last_login)` |
| **Operador clave** | `IS DISTINCT FROM` (maneja NULLs correctamente) |
| **Alternativa** | `AFTER UPDATE OF last_login` (PostgreSQL 11+) |
| **Resultado** | Trigger solo se dispara en login exitoso |
| **Próxima clase** | Ejercicios prácticos con triggers |

---

> **Tip Final del DBA Senior:**
>
> La cláusula `WHEN` en triggers es una optimización importante. Un trigger que se ejecuta innecesariamente consume recursos y puede llenar tablas de auditoría con ruido.
>
> **Mejores prácticas para condiciones WHEN:**
>
> ```sql
> -- 1. Especificar SOLO las columnas que te interesan
> CREATE TRIGGER trg_log_status_change
>     AFTER UPDATE OF status ON orders
>     FOR EACH ROW
>     WHEN (OLD.status IS DISTINCT FROM NEW.status)
>     EXECUTE FUNCTION log_status_change();
>
> -- 2. Para múltiples columnas, usar OR
> CREATE TRIGGER trg_log_important_changes
>     AFTER UPDATE ON employees
>     FOR EACH ROW
>     WHEN (OLD.salary IS DISTINCT FROM NEW.salary 
>        OR OLD.department_id IS DISTINCT FROM NEW.department_id)
>     EXECUTE FUNCTION log_employee_change();
>
> -- 3. Agregar condiciones adicionales (ej. solo cambios significativos)
> CREATE TRIGGER trg_log_significant_raise
>     AFTER UPDATE OF salary ON employees
>     FOR EACH ROW
>     WHEN (NEW.salary > OLD.salary * 1.10)  -- Aumento > 10%
>     EXECUTE FUNCTION log_significant_raise();
> ```
>
> **Próxima clase:** Resumen de la sección y ejercicios integradores con funciones, procedimientos y triggers.