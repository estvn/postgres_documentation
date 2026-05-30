# Procedimiento de Autenticación (Login) — Validación y Registro de Fallos

**Objetivos:**

- Crear un procedimiento almacenado para autenticar usuarios
- Validar usuario y contraseña usando `pgcrypto` (`crypt`)
- Actualizar `last_login` cuando la autenticación es exitosa
- Registrar intentos fallidos en una tabla de auditoría
- Manejar transacciones y mensajes de error

---

## Tablas Involucradas

### Tabla de usuarios (ya creada)

```sql
CREATE TABLE "user" (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,      -- Hash bcrypt
    last_login TIMESTAMP
);
```

### Tabla de sesiones fallidas (crear para el ejercicio)

```sql
CREATE TABLE session_failed (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50),
    attempt_time TIMESTAMP DEFAULT NOW()
);
```

> *"Cuando la persona intenta autenticarse de manera incorrecta, voy a crear un registro en mi bitácora de sesiones fallidas."*

---

## Procedimiento de Autenticación

### Estructura básica

```sql
CREATE OR REPLACE PROCEDURE user_login(
    p_username VARCHAR,
    p_password TEXT
)
LANGUAGE plpgsql AS $$
DECLARE
    v_found BOOLEAN;
BEGIN
    -- Verificar credenciales
    -- Si son correctas: actualizar last_login
    -- Si son incorrectas: registrar intento fallido
END;
$$;
```

---

## Paso 1: Verificar Credenciales

### Consulta de validación

```sql
SELECT EXISTS (
    SELECT 1 FROM "user"
    WHERE username = p_username
      AND password_hash = crypt(p_password, password_hash)
) INTO v_found;
```

### ¿Qué hace `EXISTS`?

| Resultado | `v_found` |
|-----------|-----------|
| Encontró el usuario con contraseña correcta | `TRUE` |
| No encontró (usuario no existe o contraseña incorrecta) | `FALSE` |

---

## Paso 2: Validar y Actuar (IF/ELSE)

### Estructura condicional

```sql
IF v_found THEN
    -- Login exitoso: actualizar last_login
    UPDATE "user" 
    SET last_login = NOW()
    WHERE username = p_username;
    
    RAISE NOTICE 'Usuario % autenticado correctamente', p_username;
ELSE
    -- Login fallido: registrar intento
    INSERT INTO session_failed (username, attempt_time)
    VALUES (p_username, NOW());
    
    RAISE EXCEPTION 'Usuario y/o contraseña incorrectos';
END IF;
```

---

## Procedimiento Completo

```sql
CREATE OR REPLACE PROCEDURE user_login(
    p_username VARCHAR,
    p_password TEXT
)
LANGUAGE plpgsql AS $$
DECLARE
    v_found BOOLEAN;
BEGIN
    -- Verificar si las credenciales son correctas
    SELECT EXISTS (
        SELECT 1 FROM "user"
        WHERE username = p_username
          AND password_hash = crypt(p_password, password_hash)
    ) INTO v_found;
    
    IF v_found THEN
        -- Login exitoso
        UPDATE "user" 
        SET last_login = NOW()
        WHERE username = p_username;
        
        RAISE NOTICE 'Usuario % autenticado correctamente', p_username;
    ELSE
        -- Login fallido: registrar en bitácora
        INSERT INTO session_failed (username, attempt_time)
        VALUES (p_username, NOW());
        
        RAISE EXCEPTION 'Usuario y/o contraseña incorrectos';
    END IF;
    
    COMMIT;
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error en autenticación: %', SQLERRM;
        ROLLBACK;
END;
$$;
```

---

## Ejemplos de Ejecución

### Login exitoso

```sql
CALL user_login('Fernando', '123456');
```

**Resultado:**

```
NOTICE: Usuario Fernando autenticado correctamente
CALL
```

**Efecto en tablas:**

| Tabla | Cambio |
|-------|--------|
| `user` | `last_login` actualizado a la fecha/hora actual |
| `session_failed` | Sin cambios |

### Login fallido (contraseña incorrecta)

```sql
CALL user_login('Fernando', 'wrong_password');
```

**Resultado:**

```
ERROR: Usuario y/o contraseña incorrectos
```

**Efecto en tablas:**

| Tabla | Cambio |
|-------|--------|
| `user` | Sin cambios |
| `session_failed` | Nuevo registro con username y timestamp |

### Login fallido (usuario no existe)

```sql
CALL user_login('Inexistente', '123456');
```

**Resultado:**

```
ERROR: Usuario y/o contraseña incorrectos
```

**Efecto en tablas:**

| Tabla | Cambio |
|-------|--------|
| `session_failed` | Nuevo registro con 'Inexistente' |

---

## Tarea del Instructor

### Enunciado

> *"Cuando la persona intenta autenticarse de manera incorrecta, voy a crear una nueva tabla `session_failed` para registrar el username y la fecha del intento."*

### Tabla a crear

```sql
CREATE TABLE session_failed (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50),
    attempt_time TIMESTAMP DEFAULT NOW()
);
```

### Lo que deben implementar

En el bloque `ELSE` del procedimiento:

```sql
ELSE
    INSERT INTO session_failed (username, attempt_time)
    VALUES (p_username, NOW());
    
    RAISE EXCEPTION 'Usuario y/o contraseña incorrectos';
END IF;
```

---

## Transacciones: COMMIT Implícito vs Explícito

### Comportamiento en PostgreSQL

| Tipo de objeto | Transacción automática |
|----------------|----------------------|
| **Función** | No puede tener COMMIT/ROLLBACK |
| **Procedimiento** | Puede tener COMMIT/ROLLBACK |

> *"Cuando un procedimiento almacenado tiene modificaciones como UPDATE, etc., todo se ejecuta correctamente. Al final, ustedes van a querer poner un COMMIT para impactar la base de datos."*

### Recomendación

```sql
-- Al final del procedimiento, después de todas las operaciones
COMMIT;  -- Confirmar todos los cambios
```

---

## Mejoras Posibles

### 1. Limitar intentos fallidos

```sql
-- Verificar intentos fallidos en los últimos 15 minutos
SELECT COUNT(*) INTO v_failed_attempts
FROM session_failed
WHERE username = p_username
  AND attempt_time > NOW() - INTERVAL '15 minutes';

IF v_failed_attempts >= 5 THEN
    RAISE EXCEPTION 'Demasiados intentos fallidos. Intente más tarde.';
END IF;
```

### 2. Registrar IP del intento

```sql
ALTER TABLE session_failed ADD COLUMN ip_address INET;

-- En el procedimiento (requiere pasar IP como parámetro)
INSERT INTO session_failed (username, attempt_time, ip_address)
VALUES (p_username, NOW(), p_ip_address);
```

### 3. Devolver información al cliente (usando función en lugar de procedimiento)

```sql
CREATE OR REPLACE FUNCTION user_login_auth(
    p_username VARCHAR,
    p_password TEXT
)
RETURNS TABLE(user_id INTEGER, username VARCHAR, last_login TIMESTAMP) AS $$
DECLARE
    v_user_record "user"%ROWTYPE;
BEGIN
    SELECT * INTO v_user_record
    FROM "user"
    WHERE username = p_username
      AND password_hash = crypt(p_password, password_hash);
    
    IF FOUND THEN
        UPDATE "user" SET last_login = NOW() WHERE user_id = v_user_record.user_id;
        RETURN QUERY SELECT v_user_record.user_id, v_user_record.username, NOW();
    ELSE
        INSERT INTO session_failed (username) VALUES (p_username);
        RAISE EXCEPTION 'Credenciales incorrectas';
    END IF;
END;
$$ LANGUAGE plpgsql;
```

---

## Frases Clave del Instructor

> *"Estoy tratando de hacer un ejercicio real para que ustedes lo puedan aplicar en sistemas reales."*

> *"Si el usuario y contraseña no son correctos, ni siquiera va a ejecutar la actualización."*

> *"Cuando un procedimiento almacenado tiene modificaciones como UPDATE, ustedes van a querer poner un COMMIT para impactar la base de datos."*

> *"Intentén resolver este problema. Inténtenlo hacer ustedes."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Procedimiento** | `user_login` (autentica usuarios) |
| **Verificación** | `crypt(password, password_hash) = password_hash` |
| **Login exitoso** | `UPDATE last_login` + `RAISE NOTICE` |
| **Login fallido** | `INSERT INTO session_failed` + `RAISE EXCEPTION` |
| **Nueva tabla** | `session_failed` (registra intentos fallidos) |
| **Tarea** | Implementar inserción en `session_failed` |
| **Transacción** | `COMMIT` al final del procedimiento |

---

> **Tip Final del DBA Senior:**
>
> El patrón que estamos construyendo (autenticación con hash + registro de fallos + auditoría) es el mismo que usan sistemas empresariales.
>
> **Seguridad adicional a considerar:**
>
> ```sql
> -- Tiempo de espera progresivo después de fallos
> -- Ejemplo: esperar 1 segundo después de 3 fallos, 5 segundos después de 10
> PERFORM pg_sleep(LEAST(GREATEST(v_failed_count - 2, 0) * 0.5, 10));
> ```
>
> **Nunca revelar información específica en errores:**
>
> | ❌ Mensaje inseguro | ✅ Mensaje seguro |
> |-------------------|------------------|
> | "Usuario no existe" | "Usuario y/o contraseña incorrectos" |
> | "Contraseña incorrecta para usuario X" | "Usuario y/o contraseña incorrectos" |
>
> **Próxima clase:** Triggers para automatizar el registro de login exitoso (sin modificar el procedimiento).