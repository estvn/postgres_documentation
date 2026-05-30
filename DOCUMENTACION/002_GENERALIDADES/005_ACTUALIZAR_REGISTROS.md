
# Actualización de Datos (UPDATE) y la Importancia del WHERE

**Objetivos:**

- Comprender la sintaxis del comando `UPDATE`
- Aprender por qué se necesita un identificador único para actualizar registros específicos
- Entender el peligro de omitir la cláusula `WHERE` en un `UPDATE`
- Conocer el concepto de **auto-commit** y sus riesgos
- Aplicar la restricción `UNIQUE` en el contexto de actualizaciones
- Desarrollar buenas prácticas para actualizaciones seguras

---

## La Necesidad de un Identificador Único

### Problema fundamental

En una tabla real, no podemos confiar en el contenido de los datos para identificar registros únicos.

| Problema | Ejemplo |
|----------|---------|
| **Datos no únicos por naturaleza** | Dos personas se llaman "Juan" |
| **Datos cambiantes** | El nombre "Fernando" puede actualizarse a "Alberto" |
| **Sin garantía de unicidad** | Sin `UNIQUE`, podría haber duplicados |

### Solución estándar en la industria

```sql
CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,    -- ← Identificador único, numérico, auto-incrementable
    nombre VARCHAR(100),
    email VARCHAR(100) UNIQUE
);
```

| Característica del `id` | Por qué es importante |
|------------------------|----------------------|
| **Nunca cambia** | Siempre referencia al mismo registro |
| **Siempre único** | Garantizado por la base de datos |
| **Sin significado comercial** | No importa si vale 1, 2 o 9999 |
| **Rendimiento** | Los índices por enteros son muy rápidos |

> **Tip PostgreSQL (DBA Senior):** En mis 10+ años, nunca he visto un sistema serio sin una columna `id` (o similar) como llave primaria. Las excepciones son tablas puente o sistemas muy legacy. Si están diseñando una tabla, pónganle un `id SERIAL PRIMARY KEY` automáticamente.

---

## Sintaxis del Comando UPDATE

### Estructura básica

```sql
UPDATE nombre_tabla 
SET columna1 = valor1, columna2 = valor2
WHERE condicion;
```

### Lectura en lenguaje natural

> *"Actualiza la tabla `users` establece el `name` igual a 'Fernando' donde el `name` era igual a 'Alberto'"*

```sql
UPDATE users 
SET name = 'Fernando' 
WHERE name = 'Alberto';
```

### Desglose de componentes

| Componente | Propósito | ¿Obligatorio? |
|------------|-----------|----------------|
| `UPDATE` | Indica que queremos modificar datos | ✅ Sí |
| `SET` | Define qué columna cambia y a qué valor | ✅ Sí |
| `WHERE` | Filtra qué registros se actualizan | ❌ No (¡pero PELIGROSO!) |

---

## El Peligro de Omitir WHERE

### Sin WHERE: ¡Actualiza TODA la tabla!

```sql
-- ⚠️ PELIGROSO ⚠️
UPDATE users SET name = 'Alberto';
-- Esto cambiaría TODOS los registros de la tabla a "Alberto"
```

| ¿Qué pasa si no hay WHERE? | Consecuencia |
|---------------------------|--------------|
| Se actualizan **todas** las filas de la tabla | Pérdida de datos masiva |
| No hay confirmación | Silenciosamente destructivo |
| Si auto-commit está activado | ¡Impacto inmediato y permanente! |

> **Advertencia del instructor:** "Esto le ha pasado a todos los desarrolladores. Todos nos ha pasado ejecutar un query con alguna condición mala y terminar afectando más registros de los que queríamos."

---

## Auto-Commit: ¿Amigo o Enemigo?

### ¿Qué es auto-commit?

| Valor | Comportamiento |
|-------|----------------|
| **ON (true)** | Cada `UPDATE`, `INSERT`, `DELETE` se guarda automáticamente |
| **OFF (false)** | Los cambios quedan pendientes hasta `COMMIT` explícito |

### Configuración por defecto en Table Plus

| Herramienta | Auto-commit por defecto |
|-------------|------------------------|
| Table Plus | **ON** (cambios inmediatos) |
| pgAdmin | **ON** (cambios inmediatos) |
| psql (CLI) | **OFF** (requiere `COMMIT`) |

### Recomendación del instructor

> "Yo les recomendaría altamente que ustedes desactiven el auto-commit. Cualquier modificación que yo haga mediante comandos (creación, inserción, eliminación) automáticamente afecta la base de datos y esto puede llegar a ser un problema."

**Cómo desactivar auto-commit en Table Plus:**
1. Ir a Preferencias / Settings
2. Buscar "Auto-commit"
3. Desactivar la opción

### Flujo de trabajo con auto-commit desactivado

```sql
-- Los cambios no son permanentes hasta COMMIT
UPDATE users SET name = 'Alberto' WHERE name = 'Fernando';

-- Verificar que se actualizó el registro correcto
SELECT * FROM users;

-- Si está bien:
COMMIT;

-- Si está mal:
ROLLBACK;  -- Revertir todo
```

---

## Restricciones en UPDATE

### Ejemplo: Violación de UNIQUE

**Situación:** Tabla `users` con restricción `UNIQUE(name)`

```sql
-- Estado actual de la tabla
-- | name    |
-- |---------|
-- | Fernando|
-- | Melisa  |
-- | Pedro   |

-- Intentar actualizar Fernando → Alberto
UPDATE users SET name = 'Alberto' WHERE name = 'Fernando';

-- ¿Funciona? → Sí, si "Alberto" no existe

-- Intentar actualizar Fernando → Melisa (Melisa ya existe)
UPDATE users SET name = 'Melisa' WHERE name = 'Fernando';

-- ERROR: duplicate key value violates unique constraint "users_name_key"
```

### ¿Por qué falla?

| Lo que intenta hacer | Restricción aplicada |
|---------------------|---------------------|
| Cambiar 'Fernando' → 'Melisa' | `UNIQUE(name)` |
| 'Melisa' ya existe | ❌ Violación |

> **Tip PostgreSQL:** La restricción `UNIQUE` se aplica **al final de la operación**, no fila por fila. Si en una misma sentencia `UPDATE` intentas intercambiar 'A' → 'B' y 'B' → 'A', fallará porque en medio del proceso habría duplicados temporales.

---

## Buenas Prácticas para UPDATE

### Regla de oro

> *"Antes de hacer una actualización, asegúrense de que la cláusula WHERE regresa los registros que ustedes esperan."*

### Procedimiento seguro de 3 pasos

| Paso | Comando | Propósito |
|------|---------|-----------|
| 1 | `SELECT * FROM users WHERE name = 'Fernando';` | Verificar qué registros serán afectados |
| 2 | `UPDATE users SET name = 'Alberto' WHERE name = 'Fernando';` | Ejecutar el UPDATE |
| 3 | `SELECT * FROM users WHERE name = 'Alberto';` | Verificar el resultado |

### Ver con transacción (aún más seguro)

```sql
BEGIN;  -- Iniciar transacción manual

SELECT * FROM users WHERE name = 'Fernando';  -- Ver antes

UPDATE users SET name = 'Alberto' WHERE name = 'Fernando';

SELECT * FROM users WHERE name = 'Alberto';  -- Ver después

-- Si todo está bien:
COMMIT;

-- Si algo salió mal:
ROLLBACK;
```

---

## Ejemplos Prácticos

### Ejemplo 1: Actualización simple

```sql
-- Cambiar Fernando por Alberto
UPDATE users SET name = 'Alberto' WHERE name = 'Fernando';
```

**Resultado esperado:** 1 fila actualizada (si Fernando existe)

### Ejemplo 2: Intentar actualizar a un valor existente (fallará)

```sql
-- Si Melisa ya existe, esto falla
UPDATE users SET name = 'Melisa' WHERE name = 'Fernando';
-- ERROR: duplicate key value violates unique constraint
```

### Ejemplo 3: Actualizar con condición que no coincide

```sql
-- Después de cambiar Fernando → Alberto, esta condición ya no encuentra nada
UPDATE users SET name = 'Carlos' WHERE name = 'Fernando';
-- 0 filas actualizadas (no hay error, simplemente no afecta nada)
```

---

## Resumen de Sintaxis y Atajos

| Atajo (Mac/Win) | Función |
|----------------|---------|
| `⌘↵` / `Ctrl+Enter` | Ejecutar consulta |
| `⌘R` / `Ctrl+R` | Refrescar vista de tabla |
| `⌘⇧F` / `Ctrl+Shift+F` | Formatear SQL (Beautify) |

| Comando SQL | Propósito |
|-------------|-----------|
| `UPDATE tabla SET columna = valor WHERE condicion;` | Actualización segura |
| `UPDATE tabla SET columna = valor;` | ⚠️ Actualiza TODO (peligroso) |
| `BEGIN;` | Iniciar transacción manual |
| `COMMIT;` | Confirmar cambios |
| `ROLLBACK;` | Descartar cambios |

---

## Frases Clave del Instructor

> *"Basura entra, basura sale. Si ustedes permiten almacenar basura en sus tablas, basura es lo que van a obtener."*

> *"Cosas tan pequeñas como poner un UNIQUE les va a ayudar a ahorrarse muchos dolores de cabeza. Esto es parte de un buen diseño de base de datos."*

> *"SQL termina siendo bastante apegado a cómo hablaríamos: 'actualiza la tabla users establece el nombre igual a Fernando donde el nombre era igual a Alberto'."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Comando principal** | `UPDATE` |
| **Sintaxis** | `UPDATE tabla SET columna = valor WHERE condicion` |
| **Mayor peligro** | Omitir `WHERE` → actualiza toda la tabla |
| **Auto-commit** | Activado por defecto (recomienda desactivar) |
| **Verificación pre-UPDATE** | `SELECT` con la misma condición `WHERE` |
| **Mejor práctica** | `BEGIN;` → `UPDATE` → verificar → `COMMIT` o `ROLLBACK` |
| **Restricción relevante** | `UNIQUE` también aplica en `UPDATE` |
| **Próxima sesión** | Selecciones (`SELECT`) |

---

> **Tip Final del DBA Senior:** 
> 
> El error de ejecutar un `UPDATE` o `DELETE` sin `WHERE` es un **rito de iniciación** en el mundo de las bases de datos. Todos lo hemos hecho. Yo una vez actualicé el salario de TODOS los empleados de una tabla de pruebas... que resultó ser producción. Desde ese día, tengo tres reglas:
> 
> 1. **Nunca** ejecutar un `UPDATE` o `DELETE` sin haber escrito el `WHERE` primero
> 2. **Siempre** escribir el `WHERE` como un `SELECT` para verificar antes
> 3. **Siempre** usar transacciones explícitas (`BEGIN; ... COMMIT;`) en entornos productivos
> 
> Aprender esto ahora, con una tabla simple de nombres, puede ahorrarles una pesadilla laboral más adelante.