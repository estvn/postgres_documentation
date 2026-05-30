# Preparación del Dataset — Tabla Users con Datos de Prueba

**Objetivos:**

- Preparar un dataset realista para practicar consultas SQL
- Comprender la estructura de la tabla `users` con sus columnas y tipos de datos
- Ejecutar un script de carga de datos con 1,032 registros
- Identificar las columnas clave: UUID, nombres, email, IP, followers, following
- Establecer una base común para los ejercicios del curso

---

## Dataset de Trabajo

### ¿Qué vamos a usar?

El instructor ha preparado un archivo SQL que contiene:

| Elemento | Descripción |
|----------|-------------|
| **Tabla** | `users` |
| **Cantidad de registros** | 1,032 filas |
| **Propósito** | Tener datos realistas para practicar consultas |
| **Consistencia** | Los resultados del instructor serán idénticos a los tuyos (si no modificas los datos) |

> *"Todos los resultados que yo voy a mostrarles deberían ser idénticos a los suyos. Si algo sale diferente, podemos analizar qué está sucediendo."*

---

## Estructura de la Tabla Users

### Columnas y tipos de datos

| Columna | Tipo de dato | ¿Única? | Descripción |
|---------|--------------|---------|-------------|
| `id` | `VARCHAR(36)` | ✅ Sí (llave primaria) | UUID (identificador único universal) |
| `first_name` | `VARCHAR` | ❌ No | Nombre de pila |
| `last_name` | `VARCHAR` | ❌ No | Apellido |
| `email` | `VARCHAR` | ❌ No (pero debería) | Correo electrónico |
| `ip_address` | `VARCHAR` | ❌ No | Dirección IP |
| `username` | `VARCHAR` | ✅ Sí | Nombre de usuario único |
| `followers` | `INTEGER` | ❌ No | Cantidad de seguidores |
| `following` | `INTEGER` | ❌ No | Cantidad de cuentas que sigue |

---

## UUID: Identificador Único Universal

### ¿Qué es un UUID?

| Característica | Detalle |
|----------------|---------|
| **Formato** | 36 caracteres (32 hexadecimales + 4 guiones) |
| **Ejemplo** | `550e8400-e29b-41d4-a716-446655440000` |
| **Unicidad** | Prácticamente garantizada a nivel global |
| **Generación** | `gen_random_uuid()` en PostgreSQL |

### Comparación de estrategias de ID

| Estrategia | Ejemplo | Ventajas | Desventajas |
|-----------|---------|----------|-------------|
| **SERIAL (entero)** | 1, 2, 3... | Simple, secuencial, fácil de leer | No es globalmente único |
| **UUID** | `550e8400-...` | Globalmente único, no revela cantidad | Ocupa más espacio, más lento en índices |
| **Identity** | 1, 2, 3... | Similar a SERIAL pero más estándar | Mismas desventajas |

> **Tip PostgreSQL (DBA Senior):** En PostgreSQL, uso `UUID` como llave primaria cuando:
> - Los datos vienen de múltiples fuentes (sistemas distribuidos)
> - No quiero que los usuarios adivinen cuántos registros hay
> - Seguridad por oscuridad (un ID secuencial es predecible)
> 
> Para tablas pequeñas, `SERIAL` está perfecto. Para sistemas grandes, `UUID` es mi preferencia.

---

## Generación del ID con gen_random_uuid()

### Función utilizada en el script

```sql
-- Generar un UUID aleatorio
SELECT gen_random_uuid();
-- Resultado ejemplo: '123e4567-e89b-12d3-a456-426614174000'

-- En la creación de tabla
CREATE TABLE users (
    id VARCHAR(36) DEFAULT gen_random_uuid() PRIMARY KEY,
    ...
);
```

### ¿Es obligatorio poner UUID?

No — el instructor lo usó intencionalmente para mostrar diferentes tipos de identificadores.

> *"Intencionalmente lo puse para que tengamos una idea de cómo podemos trabajarlo."*

---

## Generación del Email

### Fórmula utilizada

```sql
-- El email es una concatenación
first_name || '.' || last_name || '@' || dominio_aleatorio
```

**Ejemplo:**
| first_name | last_name | email generado |
|------------|-----------|----------------|
| John | Doe | `john.doe@ejemplo.com` |

> **Nota:** Los dominios son aleatorios, no necesariamente .com reales.

---

## Restricciones Clave

### username: Único

```sql
-- El instructor menciona explícitamente
"El user name es único. Vale la pena mencionar eso."
```

| Implicación | ¿Qué significa? |
|-------------|-----------------|
| No hay dos usuarios con el mismo `username` | Puede usarse como identificador alternativo |
| Intentar insertar duplicado daría error | Violación de `UNIQUE` constraint |

### ¿Por qué es importante?

En reportes y consultas, `username` puede usarse como identificador único si no quieres manejar el UUID largo.

---

## Carga del Dataset

### Paso a paso

1. **Abrir Table Plus** (o pgAdmin)
2. **Abrir nueva pestaña SQL** (`⌘T` o `Ctrl+T`)
3. **Copiar el script** del archivo proporcionado por el instructor
4. **Pegar en la pestaña SQL**
5. **Ejecutar** (`⌘↵` o `Ctrl+Enter`)

### Verificación

```sql
-- Contar registros para verificar
SELECT COUNT(*) FROM users;
-- Debería mostrar: 1032

-- Ver algunos registros
SELECT * FROM users LIMIT 5;

-- Verificar que username es único
SELECT COUNT(DISTINCT username) = COUNT(*) AS son_unicos FROM users;
-- Debería mostrar: true
```

---

## Exploración Inicial de los Datos

### Ejemplo de datos (aproximado)

| id (UUID) | first_name | last_name | email | username | followers | following |
|-----------|------------|-----------|-------|----------|-----------|-----------|
| 550e... | John | Doe | john.doe@... | johndoe | 150 | 200 |
| 660f... | Jane | Smith | jane.smith@... | janesmith | 320 | 180 |
| ... | ... | ... | ... | ... | ... | ... |

### Columnas numéricas para agregaciones

| Columna | Tipo de dato | Posibles agregaciones |
|---------|--------------|----------------------|
| `followers` | INTEGER | SUM, AVG, MIN, MAX, COUNT |
| `following` | INTEGER | SUM, AVG, MIN, MAX, COUNT |

### Columnas textuales para agrupaciones

| Columna | Tipo de dato | Posibles agrupaciones |
|---------|--------------|----------------------|
| `first_name` | VARCHAR | GROUP BY (nombres comunes) |
| `last_name` | VARCHAR | GROUP BY (apellidos comunes) |
| `username` | VARCHAR (único) | GROUP BY (cada grupo será 1 fila) |

---

## Advertencias y Notas

### No modificar los datos

> *"A menos de que ustedes hagan una manipulación en la data, todos los resultados que yo voy a mostrarles deberían ser idénticos a los suyos."*

| Si modificas los datos... | Consecuencia |
|---------------------------|--------------|
| Cambias followers/following | Tus agregaciones serán diferentes |
| Borras registros | Tus conteos serán diferentes |
| Cambias nombres | Tus agrupaciones serán diferentes |

**Recomendación:** Mantén una copia limpia del dataset original.

### Usuario de conexión

> *"Recuerden que estamos trabajando con un usuario que también tiene bastante acceso."*

| Usuario | Rol en la base de datos |
|---------|------------------------|
| `alumno` | Propietario de la base de datos (acceso total a `course_db`) |

Esto es normal para un entorno de aprendizaje — no te preocupes por permisos.

---

## Qué Hacer si Algo Sale Diferente

### Posibles discrepancias

| Problema | Posible causa | Solución |
|----------|---------------|----------|
| Número diferente de filas | No se ejecutó todo el script | Volver a ejecutar |
| Error en `gen_random_uuid()` | Versión antigua de PostgreSQL | Actualizar o usar `uuid_generate_v4()` |
| Violación de unicidad | El script se ejecutó dos veces | `TRUNCATE` y volver a ejecutar |

### Verificar versión de PostgreSQL

```sql
SELECT version();
```

Para UUID, necesitas PostgreSQL 13+ para `gen_random_uuid()` sin extensión.

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Dataset** | 1,032 usuarios con datos realistas |
| **Columnas clave** | id (UUID), first_name, last_name, email, ip_address, username, followers, following |
| **ID único** | `VARCHAR(36)` con `gen_random_uuid()` |
| **Username** | Único (UNIQUE constraint) |
| **Carga de datos** | Script SQL completo proporcionado |
| **Consistencia** | Los resultados serán idénticos (sin modificaciones) |
| **Próxima sesión** | Consultas con funciones agregadas sobre este dataset |

---

> **Tip Final del DBA Senior:**
> 
> Tener un dataset grande y realista es fundamental para aprender SQL. Con 1,032 registros, podremos:
> - Ver cómo se comportan las agregaciones con datos variados
> - Entender por qué `COUNT(*)` vs `COUNT(columna)` dan resultados diferentes
> - Practicar `GROUP BY` con datos que tienen valores repetidos
> - Ver el impacto de `DISTINCT` en un conjunto de datos real
> 
> **Recomendación antes de la próxima clase:**
> 1. Carga el dataset y verifica que tengas 1,032 registros
> 2. Haz un `SELECT *` rápido para familiarizarte con los datos
> 3. Pregúntate: ¿qué reportes interesantes podrías generar con estos datos?
> 
> **Nota sobre UUID:** En producción, `UUID` como llave primaria tiene la desventaja de ser malo para la fragmentación de índices si es aleatorio. PostgreSQL 13+ ofrece `gen_random_uuid()` que es aleatorio. Para índices grandes, `uuid_generate_v7()` (con componente temporal) es mejor. Pero para aprendizaje, esto es más que suficiente.