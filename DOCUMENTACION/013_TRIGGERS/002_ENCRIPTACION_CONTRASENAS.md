# Encriptación de Contraseñas con pgcrypto — Extensión y Buenas Prácticas

**Objetivos:**

- Instalar la extensión `pgcrypto` en PostgreSQL
- Encriptar contraseñas usando bcrypt (`crypt()` y `gen_salt()`)
- Comprender por qué las contraseñas en texto plano son inaceptables
- Verificar contraseñas comparando el hash almacenado
- Implementar autenticación segura en consultas SQL

---

## El Problema: Contraseñas en Texto Plano

### ❌ Lo que NO debemos hacer

```sql
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE,
    password VARCHAR(255),  -- ← ¡Texto plano! NUNCA
    last_login TIMESTAMP
);
```

> *"Nunca graben contraseñas explícitas sin encriptar. Esto es algo que no deberíamos ni siquiera mencionar en estas alturas, pero hay que evitar caer en este problema."*

### Riesgos

| Riesgo | Consecuencia |
|--------|--------------|
| Acceso a la base de datos | Todas las contraseñas quedan expuestas |
| Backup de la BD | Las contraseñas viajan sin protección |
| Logs de queries | Las contraseñas pueden aparecer en logs |
| Auditoría interna | Personal con acceso ve todas las contraseñas |

---

## Extensión pgcrypto — Instalación

### ¿Qué es pgcrypto?

Una extensión oficial de PostgreSQL que proporciona funciones criptográficas.

### Instalación

```sql
CREATE EXTENSION IF NOT EXISTS pgcrypto;
```

### Verificar instalación

```sql
-- Ver extensiones instaladas
SELECT * FROM pg_extension;

-- Ver funciones disponibles
SELECT proname, prosrc FROM pg_proc WHERE proname LIKE '%crypt%';
```

---

## Encriptación con bcrypt

### Función `crypt()` y `gen_salt()`

| Función | Propósito |
|---------|-----------|
| `gen_salt('bf')` | Genera un "salt" (sal) para bcrypt |
| `crypt(password, salt)` | Encripta la contraseña usando el salt |

### Ejemplo de encriptación

```sql
-- Encriptar contraseña '123456'
SELECT crypt('123456', gen_salt('bf'));

-- Resultado: '$2a$06$....' (string de 60+ caracteres)
```

### Características de bcrypt

| Característica | Explicación |
|----------------|-------------|
| **Salt aleatorio** | Cada encriptación produce un resultado diferente |
| **Una sola vía (hash)** | No se puede desencriptar (solo comparar) |
| **Lento a propósito** | Dificulta ataques de fuerza bruta |
| **A prueba de arcoíris** | Salt previene tablas precomputadas |

---

## Creación de la Tabla de Usuarios

### Estructura recomendada

```sql
CREATE TABLE "user" (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,    -- Almacena el hash bcrypt
    last_login TIMESTAMP
);
```

### ¿Por qué comillas dobles en "user"?

> *"User es una palabra reservada en PostgreSQL. Si quieres usar 'user' como nombre de tabla, debes ponerlo entre comillas dobles."*

---

## Insertar Usuario con Contraseña Encriptada

### Inserción segura

```sql
INSERT INTO "user" (username, password_hash)
VALUES ('Fernando', crypt('123456', gen_salt('bf')));
```

### Mismo password, hash diferente

```sql
-- Insertar otro usuario con la misma contraseña
INSERT INTO "user" (username, password_hash)
VALUES ('Melisa', crypt('123456', gen_salt('bf')));

-- Los hash serán completamente diferentes:
-- Fernando: $2a$06$abc123...
-- Melisa:   $2a$06$xyz789...
```

> *"A pesar de que son las mismas contraseñas, no hay manera visible de saber ni siquiera cuántos caracteres tienen."*

---

## Verificación de Contraseña (Login)

### Comparación segura

```sql
SELECT * FROM "user"
WHERE username = 'Fernando'
  AND password_hash = crypt('123456', password_hash);
```

### Explicación

| Componente | Propósito |
|------------|-----------|
| `crypt('123456', password_hash)` | Encripta la contraseña ingresada usando el salt almacenado |
| `= password_hash` | Compara el resultado con el hash guardado |
| Si coinciden | La contraseña es correcta |

### Retorna el usuario si la contraseña es correcta

```sql
-- Login exitoso
SELECT user_id, username FROM "user"
WHERE username = 'Fernando'
  AND password_hash = crypt('123456', password_hash);
-- Resultado: 1 fila (el usuario)

-- Login fallido (contraseña incorrecta)
SELECT user_id, username FROM "user"
WHERE username = 'Fernando'
  AND password_hash = crypt('wrong', password_hash);
-- Resultado: 0 filas
```

---

## Ejemplo Completo de Autenticación

### Función de autenticación

```sql
CREATE OR REPLACE FUNCTION authenticate_user(
    p_username VARCHAR,
    p_password TEXT
)
RETURNS TABLE(user_id INTEGER, username VARCHAR, last_login TIMESTAMP) AS $$
BEGIN
    RETURN QUERY
    SELECT u.user_id, u.username, u.last_login
    FROM "user" u
    WHERE u.username = p_username
      AND u.password_hash = crypt(p_password, u.password_hash);
    
    IF FOUND THEN
        -- Actualizar último login
        UPDATE "user" 
        SET last_login = NOW()
        WHERE username = p_username;
    END IF;
END;
$$ LANGUAGE plpgsql;
```

### Uso

```sql
-- Autenticación correcta
SELECT * FROM authenticate_user('Fernando', '123456');

-- Autenticación incorrecta
SELECT * FROM authenticate_user('Fernando', 'wrong_password');
-- Devuelve 0 filas
```

---

## Trigger para Encriptar Contraseña Automáticamente

### BEFORE INSERT/UPDATE Trigger

```sql
CREATE OR REPLACE FUNCTION encrypt_password()
RETURNS TRIGGER AS $$
BEGIN
    -- Solo encriptar si la contraseña fue proporcionada y no está ya encriptada
    IF NEW.password_hash IS DISTINCT FROM OLD.password_hash 
       AND NEW.password_hash NOT LIKE '$2a$%' THEN
        NEW.password_hash := crypt(NEW.password_hash, gen_salt('bf'));
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER encrypt_password_trigger
    BEFORE INSERT OR UPDATE OF password_hash ON "user"
    FOR EACH ROW
    EXECUTE FUNCTION encrypt_password();
```

### Inserción simplificada

```sql
-- Ahora podemos insertar la contraseña en texto plano
INSERT INTO "user" (username, password_hash) 
VALUES ('Carlos', '123456');

-- El trigger la encripta automáticamente
```

---

## Resumen de Funciones pgcrypto

| Función | Propósito | Ejemplo |
|---------|-----------|---------|
| `crypt(password, salt)` | Encripta contraseña | `crypt('123456', gen_salt('bf'))` |
| `gen_salt('bf')` | Genera salt bcrypt | `gen_salt('bf')` |
| `gen_salt('bf', 8)` | Bcrypt con factor de costo (4-31) | `gen_salt('bf', 10)` |
| `crypt(password, hash)` | Verifica contraseña | `crypt('123456', stored_hash)` |

---

## Recomendaciones de Seguridad

| Recomendación | Explicación |
|---------------|-------------|
| **Usar bcrypt** | Es resistente a ataques de fuerza bruta |
| **Nunca contraseñas en texto plano** | Encriptar siempre, en la BD |
| **Usar HTTPS** | Proteger contraseñas en tránsito |
| **Factor de costo adecuado** | `gen_salt('bf', 10)` (por defecto) |
| **No logs de contraseñas** | Evitar que aparezcan en logs de consultas |
| **Manejo de errores genérico** | No revelar si falló usuario o contraseña |

### Ejemplo de costo

```sql
-- Mayor costo = más seguro pero más lento
SELECT crypt('123456', gen_salt('bf', 12));
-- El 12 representa 2^12 iteraciones (~4096)
```

---

## Frases Clave del Instructor

> *"Nunca graben contraseñas explícitas sin encriptar. Esto es algo que no deberíamos ni siquiera mencionar en estas alturas."*

> *"A pesar de que son las mismas contraseñas, no hay manera visible de saber ni siquiera cuántos caracteres tienen."*

> *"Si la contraseña es correcta, me va a regresar el registro. Básicamente ya tenemos nuestro sistema de encriptación de contraseñas."*

> *"Recuerden nunca grabar esas contraseñas de manera explícita para que nadie las pueda ver."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Extensión** | `pgcrypto` (encriptación criptográfica) |
| **Instalación** | `CREATE EXTENSION pgcrypto` |
| **Encriptación** | `crypt('password', gen_salt('bf'))` |
| **Verificación** | `crypt('password', password_hash) = password_hash` |
| **Tabla user** | Usar comillas dobles ("user") por ser palabra reservada |
| **Seguridad** | Contraseñas nunca en texto plano |
| **Próxima clase** | Triggers para login history (éxitos y fallos) |

---

> **Tip Final del DBA Senior:**
>
> La seguridad de contraseñas es un tema **no negociable**. El 99% de las violaciones de datos ocurren por contraseñas mal almacenadas.
>
> **Reglas de oro:**
> 1. **Nunca almacenar contraseñas en texto plano** (nunca, jamás, bajo ninguna circunstancia)
> 2. **Usar bcrypt o argon2** (son los algoritmos recomendados actualmente)
> 3. **Nunca implementar tu propio cifrado** (usa `pgcrypto` o librerías probadas)
> 4. **Usar HTTPS en la aplicación** (las contraseñas viajan encriptadas)
> 5. **Manejo de errores genérico** (no decir "usuario incorrecto" vs "contraseña incorrecta")
>
> **Ejemplo de login con seguridad adicional:**
> ```sql
> -- Limitar intentos de login fallidos
> CREATE TABLE login_attempts (
>     user_id INTEGER REFERENCES "user"(user_id),
>     attempt_time TIMESTAMP DEFAULT NOW(),
>     success BOOLEAN
> );
> 
> -- Trigger que bloquea después de 5 fallos
> -- (implementación en próxima clase)
> ```
>
> **Próxima clase:** Triggers para registrar login exitosos (historial) y login fallidos (seguridad).