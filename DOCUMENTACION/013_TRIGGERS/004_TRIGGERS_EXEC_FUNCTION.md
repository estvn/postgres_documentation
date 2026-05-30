# Triggers (Disparadores) — Creación y Funcionamiento para Auditoría de Login

**Objetivos:**

- Comprender la sintaxis de `CREATE TRIGGER` y sus componentes
- Distinguir entre `BEFORE` y `AFTER` triggers
- Utilizar las variables `OLD` y `NEW` dentro de funciones de trigger
- Crear una función que retorna `TRIGGER`
- Asociar un trigger a una tabla específica
- Identificar problemas comunes (disparo por cualquier actualización)

---

## ¿Qué es un Trigger?

### Definición

> *"Un trigger es un procedimiento automático que se ejecuta cuando algo sucede en una tabla (INSERT, UPDATE, DELETE). También hay personas que los conocen como observables."*

### Componentes de un Trigger

| Componente | Propósito |
|------------|-----------|
| **Evento** | Qué acción lo dispara (INSERT, UPDATE, DELETE) |
| **Momento** | Cuándo se ejecuta (BEFORE / AFTER) |
| **Tabla** | En qué tabla está pendiente |
| **Función** | Qué código se ejecuta |
| **Frecuencia** | Por fila (`FOR EACH ROW`) o por sentencia (`FOR EACH STATEMENT`) |

---

## Tablas para el Ejercicio

### Tabla de usuarios (existente)

```sql
CREATE TABLE "user" (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE,
    password_hash TEXT,
    last_login TIMESTAMP
);
```

### Tabla de sesiones (historial de logins)

```sql
CREATE TABLE session (
    id SERIAL PRIMARY KEY,
    user_login_id INTEGER,      -- Referencia al user_id
    login_time TIMESTAMP
);
```

> *"Voy a grabar una nueva tabla 'session' para registrar cada vez que un usuario se autentica exitosamente."*

---

## Paso 1: Crear la Función del Trigger

### Sintaxis básica

```sql
CREATE OR REPLACE FUNCTION nombre_funcion()
RETURNS TRIGGER AS $$
BEGIN
    -- Lógica del trigger
    RETURN NEW;  -- o RETURN OLD, o RETURN NULL
END;
$$ LANGUAGE plpgsql;
```

### Función para registrar sesión

```sql
CREATE OR REPLACE FUNCTION create_session_log()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO session (user_login_id, login_time)
    VALUES (NEW.user_id, NOW());
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
```

### ¿Por qué `RETURN NEW`?

| Valor de retorno | Significado |
|------------------|-------------|
| `RETURN NEW` | Continúa con la operación (INSERT/UPDATE) |
| `RETURN OLD` | En DELETE, indica qué eliminar |
| `RETURN NULL` | Cancela la operación (no se ejecuta) |

---

## Paso 2: Crear el Trigger

### Sintaxis completa

```sql
CREATE TRIGGER nombre_trigger
    { BEFORE | AFTER | INSTEAD OF } { INSERT | UPDATE | DELETE }
    ON nombre_tabla
    [FOR EACH ROW]
    EXECUTE FUNCTION nombre_funcion();
```

### Trigger para AFTER UPDATE

```sql
CREATE TRIGGER trigger_create_session
    AFTER UPDATE ON "user"
    FOR EACH ROW
    EXECUTE FUNCTION create_session_log();
```

### Desglose del comando

| Componente | Valor | Significado |
|------------|-------|-------------|
| `AFTER` | Después de la operación | La actualización ya ocurrió |
| `UPDATE` | Evento | Se dispara en actualizaciones |
| `ON "user"` | Tabla monitoreada | Tabla de usuarios |
| `FOR EACH ROW` | Por cada fila | Si se actualizan 10 filas, se ejecuta 10 veces |
| `EXECUTE FUNCTION` | Función a llamar | `create_session_log()` |

---

## Paso 3: Probar el Trigger

### Login exitoso (actualiza last_login)

```sql
CALL user_login('Fernando', '123456');
```

### Verificar sesiones registradas

```sql
SELECT * FROM session ORDER BY id DESC;
```

**Resultado:**

| id | user_login_id | login_time |
|----|---------------|------------|
| 1 | 2 | 2024-01-15 14:30:00 |

---

## El Problema Identificado

### ¿Qué está mal?

El trigger se dispara **cada vez** que se actualiza la tabla `user`, no solo cuando cambia `last_login`.

```sql
-- Esto también crea un registro en session
UPDATE "user" SET username = 'Juan' WHERE user_id = 2;
```

| Actualización | ¿Debe crear sesión? |
|---------------|---------------------|
| Cambio de `last_login` (login exitoso) | ✅ Sí |
| Cambio de `username` | ❌ No |
| Cambio de `password_hash` | ❌ No |

> *"El problema es que tiene mucho sentido. Estoy diciendo que cada vez que se actualiza el usuario, quiero crear una sesión, lo cual no es correcto."*

---

## Solución: Filtrar con WHEN o IF

### Opción 1: Condición `WHEN` en el trigger (PostgreSQL 9.0+)

```sql
CREATE TRIGGER trigger_create_session
    AFTER UPDATE OF last_login ON "user"
    FOR EACH ROW
    WHEN (OLD.last_login IS DISTINCT FROM NEW.last_login)
    EXECUTE FUNCTION create_session_log();
```

### Opción 2: Condición `IF` dentro de la función

```sql
CREATE OR REPLACE FUNCTION create_session_log()
RETURNS TRIGGER AS $$
BEGIN
    -- Solo registrar si last_login cambió
    IF OLD.last_login IS DISTINCT FROM NEW.last_login THEN
        INSERT INTO session (user_login_id, login_time)
        VALUES (NEW.user_id, NOW());
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
```

### ¿Por qué `IS DISTINCT FROM`?

| Comparación | `OLD = NEW` | `IS DISTINCT FROM` |
|-------------|-------------|---------------------|
| 5 = 5 | ✅ True | ❌ False (son iguales) |
| 5 = 6 | ❌ False | ✅ True (son distintos) |
| NULL = NULL | ❌ False (NULL no es igual) | ❌ False (son indistintos) |
| 5 = NULL | ❌ False | ✅ True (5 distinto de NULL) |

> *"Usamos `IS DISTINCT FROM` para manejar correctamente los NULLs."*

---

## Función Mejorada con Validación de Cambio

```sql
CREATE OR REPLACE FUNCTION create_session_log()
RETURNS TRIGGER AS $$
BEGIN
    -- Solo insertar en session si last_login cambió realmente
    IF OLD.last_login IS DISTINCT FROM NEW.last_login THEN
        INSERT INTO session (user_login_id, login_time)
        VALUES (NEW.user_id, NOW());
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
```

---

## Verificación del Comportamiento Corregido

### Login exitoso (cambia last_login) → ✅ Crea sesión

```sql
CALL user_login('Fernando', '123456');
-- Ver: 1 registro nuevo en session
```

### Cambio de username (no cambia last_login) → ❌ No crea sesión

```sql
UPDATE "user" SET username = 'Fernando2' WHERE user_id = 2;
-- Ver: No hay nuevo registro en session
```

---

## Otras Variables de Trigger

| Variable | Contenido | Disponible en |
|----------|-----------|---------------|
| `NEW` | Nuevos valores (después de la operación) | INSERT, UPDATE |
| `OLD` | Valores antiguos (antes de la operación) | UPDATE, DELETE |
| `TG_OP` | Operación que disparó (`INSERT`, `UPDATE`, `DELETE`) | Todos |
| `TG_TABLE_NAME` | Nombre de la tabla | Todos |

### Ejemplo con `TG_OP`

```sql
CREATE OR REPLACE FUNCTION audit_trigger()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log (action, data) VALUES ('INSERT', NEW::TEXT);
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log (action, data) VALUES ('UPDATE', OLD::TEXT || ' → ' || NEW::TEXT);
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log (action, data) VALUES ('DELETE', OLD::TEXT);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
```

---

## Eliminación de Triggers

```sql
-- Eliminar trigger específico
DROP TRIGGER trigger_create_session ON "user";

-- Eliminar función del trigger
DROP FUNCTION create_session_log();
```

---

## Frases Clave del Instructor

> *"Un trigger es un procedimiento automático. Es dependiente de cuando algo sucede en la tabla (inserción, actualización, eliminación)."*

> *"Hay personas que conocen los triggers como observables."*

> *"El problema es que tiene mucho sentido. Estoy diciendo que cada vez que se actualiza el usuario quiero crear una sesión, lo cual no es correcto."*

> *"Solo debería suceder cuando cambia el valor de last_login en nuestra tabla de usuario."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Trigger** | Procedimiento automático en eventos de tabla |
| **Eventos** | INSERT, UPDATE, DELETE |
| **Momentos** | BEFORE / AFTER |
| **Función de trigger** | `RETURNS TRIGGER` |
| **Variables** | `OLD` (antes), `NEW` (después) |
| **Asociación** | `CREATE TRIGGER ... EXECUTE FUNCTION` |
| **Problema** | Trigger disparaba en cualquier UPDATE |
| **Solución** | `WHEN` o `IF` con `IS DISTINCT FROM` |
| **Próxima clase** | Mejorar trigger para solo responder a cambios de last_login |

---

> **Tip Final del DBA Senior:**
>
> Los triggers son herramientas poderosas pero deben usarse con precisión. Un trigger mal diseñado puede:
> - Crear registros innecesarios (como vimos)
> - Causar recursión infinita
> - Degradar el rendimiento de escritura
>
> **Buenas prácticas con triggers:**
>
> ```sql
> -- 1. Siempre especificar columnas si solo algunas interesan
> CREATE TRIGGER trg_log_login
>     AFTER UPDATE OF last_login ON "user"
>     FOR EACH ROW
>     WHEN (OLD.last_login IS DISTINCT FROM NEW.last_login)
>     EXECUTE FUNCTION log_login();
>
> -- 2. Usar FOR EACH ROW solo si es necesario
> -- FOR EACH STATEMENT ejecuta una vez por sentencia (más eficiente)
>
> -- 3. Mantener la lógica del trigger simple
> -- Las operaciones pesadas pertenecen a procedures separados
> ```
>
> **Próxima clase:** Mejorar el trigger para que solo responda a cambios en `last_login` y también registrar login fallidos desde el procedimiento.