# UUID — Identificadores Únicos Universales como Llaves Primarias

**Objetivos:**

- Comprender qué es un UUID y sus ventajas como llave primaria
- Generar UUIDs con `gen_random_uuid()` (nativo en PostgreSQL 13+)
- Instalar la extensión `uuid-ossp` para versiones adicionales de UUID
- Crear tablas con UUID como llave primaria con valor por defecto
- Aprender a eliminar la extensión si no es necesaria

---

## ¿Qué es un UUID?

**UUID** (Universally Unique Identifier) es un identificador de 128 bits representado como 32 caracteres hexadecimales en formato `8-4-4-4-12`.

**Ejemplo:** `550e8400-e29b-41d4-a716-446655440000`

### Ventajas de usar UUID

| Ventaja | Explicación |
|---------|-------------|
| **Globalmente único** | El cliente puede generar el UUID sin consultar la base de datos |
| **No secuencial** | No revela cuántos registros hay en la tabla |
| **Seguro para APIs** | No se puede adivinar el próximo ID |
| **Fusionar bases de datos** | No hay conflicto de IDs entre diferentes sistemas |
| **Distribuido** | Ideal para sistemas con múltiples servidores |

> *"Hay personas que no son muy devotas de usar UUID, pero son bastante utilizados allá afuera. Tienen la ventaja de que el cliente puede generar el UUID y la base de datos ya sabe que va a ser único."*

---

## Método 1: gen_random_uuid() (Nativo PostgreSQL 13+)

### Sintaxis básica

```sql
SELECT gen_random_uuid();
```

**Resultado:** `f47ac10b-58cc-4372-a567-0e02b2c3d479`

### Características

| Aspecto | Detalle |
|---------|---------|
| **Disponibilidad** | PostgreSQL 13 o superior (sin extensión) |
| **Versión UUID** | Versión 4 (aleatorio) |
| **Formato** | Estándar RFC 4122 |

---

## Método 2: Extensión uuid-ossp (Versiones adicionales)

### Instalación de la extensión

```sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
```

### Funciones disponibles

| Función | Versión | Descripción |
|---------|---------|-------------|
| `uuid_generate_v1()` | Versión 1 | Basado en timestamp y MAC address |
| `uuid_generate_v3()` | Versión 3 | Basado en namespace MD5 |
| `uuid_generate_v4()` | Versión 4 | Aleatorio (similar a gen_random_uuid) |
| `uuid_generate_v5()` | Versión 5 | Basado en namespace SHA-1 |

### Ejemplos

```sql
-- UUID versión 1 (timestamp + MAC)
SELECT uuid_generate_v1();   -- 6ba7b810-9dad-11d1-80b4-00c04fd430c8

-- UUID versión 4 (aleatorio)
SELECT uuid_generate_v4();   -- 123e4567-e89b-12d3-a456-426614174000
```

> *"Si intentan llamar estas funciones sin instalar la extensión, la función no existe. Tienen que instalarla primero."*

---

## Tabla con UUID como Llave Primaria

### Crear tabla con UUID auto-generado

```sql
CREATE TABLE users5 (
    user_id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    username VARCHAR(50)
);
```

### Insertar datos

```sql
-- Sin especificar UUID (se genera automáticamente)
INSERT INTO users5 (username) VALUES ('Fernando');
-- Resultado: user_id = 'f47ac10b-58cc-4372-a567-0e02b2c3d479'

-- Especificando UUID manualmente
INSERT INTO users5 (user_id, username) 
VALUES ('123e4567-e89b-12d3-a456-426614174000', 'Melisa');
```

### Validación de tipo

```sql
-- ❌ Esto falla: 'Fernando' no es un UUID válido
INSERT INTO users5 (user_id, username) VALUES ('Fernando', 'Carlos');
-- ERROR: invalid input syntax for type uuid
```

> *"Si intento ingresar algo que no es un UUID, me va a dar un error. Esto también me gusta mucho de PostgreSQL."*

---

## Verificar Extensión Instalada

```sql
-- Ver todas las extensiones instaladas
SELECT * FROM pg_extension;

-- Verificar específicamente uuid-ossp
SELECT * FROM pg_extension WHERE extname = 'uuid-ossp';
```

---

## Eliminar la Extensión (si es necesario)

### Desinstalación

```sql
DROP EXTENSION IF EXISTS "uuid-ossp";
```

### Advertencia

> *"Si ya no necesitan generar UUIDs, realmente no las pueden eliminar manualmente... No es tan fácil como click derecho y drop. Pero estas funciones son bastante ligeras y no estorban mucho en la base de datos."*

**Lo que debes saber:**

| Situación | Se puede eliminar |
|-----------|------------------|
| Extensión instalada pero no usada | ✅ Sí, con `DROP EXTENSION` |
| Tablas usando tipos UUID | ❌ No (hay dependencias) |
| Funciones de la extensión en uso | ❌ No |

---

## UUID vs SERIAL: Comparativa

| Característica | `SERIAL` | `UUID` |
|----------------|----------|--------|
| **Tamaño en disco** | 4 bytes | 16 bytes |
| **Legibilidad para humanos** | ✅ Fácil (1, 2, 3...) | ❌ Difícil (código largo) |
| **Secuencial** | ✅ Sí | ❌ No (aleatorio) |
| **Generación offline** | ❌ No (requiere DB) | ✅ Sí (cliente puede generar) |
| **Rendimiento de índices** | ✅ Muy rápido | ⚠️ Más lento (por tamaño) |
| **Unicidad global** | ❌ Solo en una DB | ✅ Sí (teóricamente) |
| **Predicción de IDs** | ✅ Fácil | ❌ Imposible |

---

## ¿Cuándo usar UUID?

| Caso de uso | ¿Usar UUID? |
|-------------|--------------|
| APIs públicas (no mostrar cantidad de registros) | ✅ Sí |
| Sistemas distribuidos (múltiples servidores) | ✅ Sí |
| Necesitas generar IDs sin consultar la DB | ✅ Sí |
| Fusionar bases de datos de diferentes fuentes | ✅ Sí |
| Tabla pequeña, uso interno | ❌ No (usar SERIAL) |
| Rendimiento extremo en tablas enormes | ❌ No (usar BIGINT) |

---

## Resumen de Sintaxis

| Operación | Código |
|-----------|--------|
| Generar UUID (nativo) | `SELECT gen_random_uuid()` |
| Instalar extensión | `CREATE EXTENSION "uuid-ossp"` |
| UUID v1 (timestamp) | `SELECT uuid_generate_v1()` |
| UUID v4 (aleatorio) | `SELECT uuid_generate_v4()` |
| Tabla con UUID PK | `id UUID DEFAULT gen_random_uuid() PRIMARY KEY` |
| Eliminar extensión | `DROP EXTENSION "uuid-ossp"` |

---

## Frases Clave del Instructor

> *"Los UUID son identificadores únicos para nuestros registros. Son bastante utilizados allá afuera."*

> *"Tienen la ventaja de que el cliente puede generar el UUID y la base de datos ya sabe que va a ser único."*

> *"Si intentan llamar estas funciones sin instalar la extensión, la función no existe. Tienen que instalarla primero."*

> *"Si intento ingresar algo que no es un UUID, me va a dar un error. Esto también me gusta mucho de PostgreSQL."*

> *"Estas funciones son bastante ligeras y no estorban mucho en la base de datos."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **UUID nativo (PG 13+)** | `gen_random_uuid()` |
| **Extensión adicional** | `uuid-ossp` (más versiones) |
| **Instalar extensión** | `CREATE EXTENSION "uuid-ossp"` |
| **Eliminar extensión** | `DROP EXTENSION "uuid-ossp"` |
| **Tabla con UUID** | `id UUID DEFAULT gen_random_uuid() PRIMARY KEY` |
| **Validación de tipo** | PostgreSQL rechaza valores no UUID |
| **Próxima clase** | Secuencias desde cero y gestión avanzada |

---

> **Tip Final del DBA Senior:**
>
> La elección entre `SERIAL`/`BIGSERIAL` y `UUID` es una de las decisiones más debatidas en diseño de bases de datos.
>
> **Mi recomendación según el escenario:**
>
> | Escenario | Elección |
> |-----------|----------|
> | Proyecto pequeño/mediano, equipo pequeño | `BIGSERIAL` o `IDENTITY` |
> | API pública, no quieres exponer cantidad de registros | `UUID` |
> | Sistema distribuido con múltiples escritores | `UUID` |
> | Tabla enorme (>100M filas), rendimiento crítico | `BIGINT` con `IDENTITY` |
> | Necesitas que el frontend genere IDs offline | `UUID` |
>
> **Ejemplo híbrido (lo mejor de ambos mundos):**
> ```sql
> CREATE TABLE orders (
>     id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,  -- Para JOINs rápidos
>     public_id UUID DEFAULT gen_random_uuid() UNIQUE,     -- Para APIs
>     -- ... columnas
> );
> -- Usar public_id en la API, id en JOINs internos
> ```
>
> **Próxima clase:** Secuencias desde cero: cómo crearlas, gestionarlas y usarlas manualmente.