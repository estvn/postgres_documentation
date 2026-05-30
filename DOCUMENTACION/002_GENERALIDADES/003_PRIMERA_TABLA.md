
# Creación de Tablas con SQL — Comandos DDL

**Objetivos:**

- Crear tablas usando comandos SQL (no solo gestores visuales)
- Aprender los atajos de teclado esenciales en Table Plus (⌘E/⌘T, ⌘R, ⌘↵)
- Comprender la sintaxis básica de `CREATE TABLE`
- Diferenciar entre restricciones a nivel de columna vs nivel de tabla
- Implementar la restricción `UNIQUE` y entender su comportamiento
- Entender el concepto de `COMMIT` vs `ROLLBACK` ante violaciones de restricciones

---

## Métodos para Crear Tablas

| Método | Cuándo usarlo | Ventaja |
|--------|---------------|---------|
| **Gestor visual** (Table Plus, pgAdmin) | Rapidez, exploración inicial | Intuitivo, sin recordar sintaxis |
| **SQL manual** (`CREATE TABLE`) | Aprendizaje, scripts reproducibles, control fino | Entiendes qué pasa, versionable |

> **Recomendación del instructor:** Aunque el instructor prefiere SQL manual para aprender, en la vida real usarán ambos métodos. SQL manual es superior para **scripts de migración** y **control de versiones** (Git). Los clics no se versionan fácilmente.

---

## Atajos de Teclado Esenciales en Table Plus

| Atajo (Mac) | Atajo (Win/Linux) | Función |
|-------------|-------------------|---------|
| `⌘E` o `⌘T` | `Ctrl+E` o `Ctrl+T` | Abrir nueva pestaña SQL |
| `⌘W` | `Ctrl+W` | Cerrar pestaña actual |
| `⌘↵` (Enter) | `Ctrl+Enter` | Ejecutar consulta SQL |
| `⌘R` | `Ctrl+R` | Refrescar árbol de objetos (tablas, vistas, etc.) |
| `⌘⇧F` (⌘Shift+F) | `Ctrl+Shift+F` | Formatear SQL (Beautify) |

> **Tip del instructor:** "Me interesa que se memoricen esa forma de abrir rápidamente (⌘E/⌘T) porque si estamos en el trabajo y tienen dos tabs abiertos... así es fácil de trabajar. Muy similar a Google Chrome."

---

## Primera Sentencia SQL: CREATE TABLE

### Sintaxis básica

```sql
CREATE TABLE nombre_tabla (
    nombre_columna tipo_dato [restricciones],
    nombre_columna2 tipo_dato [restricciones]
);
```

### Nuestra primera tabla: `users`

```sql
CREATE TABLE users (
    name VARCHAR(10) UNIQUE
);
```

> **Nota sobre el punto y coma (`;`):** En SQL, el punto y coma **NO** es obligatorio si es una sola instrucción. Pero **es muy recomendado** porque:
> - Delimita explícitamente el fin de la instrucción
> - Permite múltiples instrucciones en un mismo script
> - Es estándar en todos los motores SQL

### Desglose de la instrucción

| Componente | Valor | Significado |
|------------|-------|-------------|
| `CREATE TABLE` | Palabra reservada | Comando DDL para crear tablas |
| `users` | Identificador | Nombre de la tabla (minúsculas es común en PostgreSQL) |
| `name` | Identificador | Nombre de la columna |
| `VARCHAR(10)` | Tipo de dato | Cadena de texto con máximo 10 caracteres |
| `UNIQUE` | Restricción | No puede haber dos valores iguales en esta columna |

> **Tip PostgreSQL (DBA Senior):** Usar `VARCHAR(10)` significa que "Ana" es válido (3 caracteres), pero "Anastasia" (8) y "Anastasia López" (16) no pasarían. En PostgreSQL, `VARCHAR` sin longitud (`VARCHAR`) es equivalente a `TEXT` — sin límite. La longitud es una validación adicional.

---

## Comillas Dobles en Nombres de Tablas/Columnas

```sql
-- Sin comillas (recomendado)
CREATE TABLE users (...);

-- Con comillas dobles (caso específico)
CREATE TABLE "users" (...);
```

| Caso | Necesita comillas dobles | Ejemplo |
|------|-------------------------|---------|
| Nombres sin caracteres especiales | ❌ No | `users`, `name`, `email` |
| Nombres con mayúsculas (deseadas) | ✅ Sí | `"Users"` (diferente de `users`) |
| Nombres con espacios | ✅ Sí | `"user names"` |
| Nombres con palabras reservadas | ✅ Sí | `"table"`, `"select"` |

> **Recomendación del DBA:** Usen **snake_case** (minúsculas con guiones bajos) sin comillas. Ej: `user_accounts`, `created_at`, `is_active`. Es el estilo estándar en PostgreSQL y evita problemas.

---

## Restricciones (Constraints)

### ¿Qué son?

Reglas que la base de datos aplica automáticamente para garantizar la integridad de los datos.

### Tipos de restricciones

| Restricción | Propósito |
|-------------|-----------|
| `NOT NULL` | El campo no puede estar vacío (NULL) |
| `UNIQUE` | El valor debe ser único en toda la columna |
| `PRIMARY KEY` | UNIQUE + NOT NULL + identifica cada fila |
| `CHECK` | Condición personalizada (ej: `edad >= 18`) |
| `FOREIGN KEY` | Relación con otra tabla |

### Nivel de aplicación

| Nivel | Ejemplo | Cuándo usar |
|-------|---------|-------------|
| **Columna** | `name VARCHAR(10) UNIQUE` | Restricción afecta solo esa columna |
| **Tabla** | `CONSTRAINT pk_users PRIMARY KEY (id, tenant_id)` | Restricción involucra múltiples columnas |

> **Ejemplo de restricción a nivel tabla:**
> ```sql
> CREATE TABLE user_roles (
>     user_id INT,
>     role_id INT,
>     UNIQUE(user_id, role_id)  -- La combinación es única
> );
> ```

---

## El Problema del Trailing Comma (Coma al Final)

```sql
-- ✅ Correcto
CREATE TABLE users (
    name VARCHAR(10) UNIQUE
);

-- ❌ Incorrecto (coma después de la última columna)
CREATE TABLE users (
    name VARCHAR(10) UNIQUE,
);
```

| Situación | ¿Coma al final? |
|-----------|-----------------|
| Hay más columnas después | ✅ Sí, se pone coma |
| Es la última columna | ❌ No, NO se pone coma |

> **Error típico:** Dejar una coma después de la última definición de columna. PostgreSQL lanzará un error de sintaxis.

---

## Ejecución y Verificación

### Ejecutar la consulta

| Atajo | Resultado |
|-------|-----------|
| `⌘↵` (Mac) / `Ctrl+Enter` (Win) | Ejecuta la instrucción SQL donde está el cursor |

### Posibles mensajes

| Mensaje | Significado |
|---------|-------------|
| `CREATE TABLE` | ✅ Éxito — tabla creada |
| `ERROR: relation "users" already exists` | ❌ La tabla ya existe |

### Refrescar para ver la tabla

Presionar `⌘R` (Mac) / `Ctrl+R` (Win) para refrescar el árbol de objetos.

---

## La Restricción UNIQUE en Acción

### Comportamiento esperado

```sql
-- Insertar primer registro ✅
INSERT INTO users (name) VALUES ('Ana');

-- Insertar segundo registro con mismo nombre ❌
INSERT INTO users (name) VALUES ('Ana');
-- ERROR: duplicate key value violates unique constraint "users_name_key"
```

### Demostración práctica en Table Plus

| Paso | Acción | Estado |
|------|--------|--------|
| 1 | Insertar "Ana" | ✅ COMMIT exitoso |
| 2 | Insertar "Ana" nuevamente (en memoria) | ⚠️ Sin error todavía |
| 3 | Presionar `⌘S` (COMMIT) | ❌ Error: violación UNIQUE |

### ¿Por qué el error aparece AL hacer COMMIT?

```
Escritorio de trabajo de Table Plus:
┌─────────────────────────────────────────────────┐
│  Modo "borrador" (draft)                        │
│  ┌─────────────┐                                │
│  │ "Ana" (1)   │ ← Ya persistido (COMMIT previo)│
│  │ "Ana" (2)   │ ← En memoria, no validado     │
│  └─────────────┘                                │
│                                                  │
│  Al hacer COMMIT:                               │
│  PostgreSQL valida: "UNIQUE violation" ❌       │
└─────────────────────────────────────────────────┘
```

---

## COMMIT vs ROLLBACK (Repaso)

| Operación | Atajo | Efecto |
|-----------|-------|--------|
| **COMMIT** | `⌘S` | Confirma cambios pendientes, los hace permanentes |
| **ROLLBACK** | `⌘S` con cambios conflictivos? | En Table Plus, si hay error, puedes revertir o descartar |

> **En PostgreSQL nativo:** `BEGIN;` inicia transacción, `COMMIT;` confirma, `ROLLBACK;` descarta. Table Plus abstrae esto visualmente.

---

## SQL Beautify (Formateo de Código)

### Atajo
- Mac: `⌘⇧F` (⌘ + Shift + F)
- Windows/Linux: `Ctrl+Shift+F`

### Antes del formateo
```sql
create table users (name varchar(10) unique);
```

### Después del formateo
```sql
CREATE TABLE users (
    name VARCHAR(10) UNIQUE
);
```

| Beneficio | Explicación |
|-----------|-------------|
| **Legibilidad** | Palabras reservadas en mayúsculas |
| **Estandarización** | Sangrías consistentes |
| **Mantenibilidad** | Fácil modificar estructura |

> **Estándar de la industria:** Palabras reservadas en **MAYÚSCULAS** (SELECT, INSERT, CREATE, UPDATE). Nombres de tablas/columnas en **minúsculas** o **snake_case**.

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Tema principal** | Creación de tablas con SQL (`CREATE TABLE`) |
| **Tabla creada** | `users` (columna: `name VARCHAR(10) UNIQUE`) |
| **Atajos clave** | `⌘E` (nueva query), `⌘↵` (ejecutar), `⌘R` (refresh), `⌘⇧F` (formatear) |
| **Restricción usada** | `UNIQUE` — evita valores duplicados |
| **Conceptos** | COMMIT (confirmar), ROLLBACK (revertir), constraints nivel columna/tabla |
| **Error común** | Trailing comma (coma al final de la última columna) |
| **Próxima sesión** | Inserciones con SQL (`INSERT`) |

---

> **Tip PostgreSQL (DBA Senior):** Siempre, **siempre** lean los mensajes de error. PostgreSQL tiene algunos de los mensajes de error más claros de la industria. "duplicate key value violates unique constraint" les dice exactamente qué pasó y qué constraint violaron. Eso es información de depuración invaluable.

> **Sobre `VARCHAR(10)`:** En una base de datos real, probablemente usarían `VARCHAR(50)` o `VARCHAR(100)` para nombres. Pero la idea es la misma: limite la entrada para evitar abusos (alguien poniendo 10,000 caracteres). Siempre piensen en límites razonables desde el diseño inicial.

> **Práctica recomendada:** Crear una tabla, insertar datos válidos, intentar insertar datos duplicados, observar el error. Ese ciclo (prueba → error → comprensión) es la forma más rápida de aprender. No le tengan miedo a los errores.