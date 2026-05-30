# Eliminación de Datos (DELETE) y Destrucción de Tablas (DROP/TRUNCATE)

**Objetivos:**

- Dominar la sintaxis de `DELETE FROM` para eliminar registros
- Aprender la buena práctica de verificar con `SELECT` antes de eliminar
- Comprender los peligros de omitir la cláusula `WHERE` en `DELETE`
- Diferenciar entre `DROP TABLE` y `TRUNCATE TABLE`
- Reconocer la importancia de desactivar auto-commit en entornos productivos
- Conocer las implicaciones de integridad referencial al destruir tablas

---

## DELETE FROM: Eliminación de Registros

### Sintaxis básica

```sql
DELETE FROM nombre_tabla WHERE condición;
```

### Comparación SELECT vs DELETE

| Operación | Comando | Propósito |
|-----------|---------|-----------|
| **Verificar** | `SELECT * FROM users WHERE name = 'Pedro'` | Ver qué registros serán afectados |
| **Eliminar** | `DELETE FROM users WHERE name = 'Pedro'` | Eliminar exactamente esos registros |

> *"La buena práctica sería acostumbrarse a hacer el WHERE y mirar mediante un SELECT qué información es la que quieren eliminar. Ese sería el WHERE que quiero aplicar."*

### Ejemplo práctico

```sql
-- PASO 1: Verificar qué se va a eliminar
SELECT * FROM users WHERE name = 'Pedro';

-- Resultado: | name  |
--            | Pedro |

-- PASO 2: Eliminar (si es correcto)
DELETE FROM users WHERE name = 'Pedro';
-- Mensaje: "1 registro afectado"

-- PASO 3: Confirmar la eliminación
SELECT * FROM users WHERE name = 'Pedro';
-- Resultado: 0 registros
```

---

## El Peligro de DELETE sin WHERE

### ¿Qué pasa si omitimos WHERE?

```sql
-- ⚠️ EXTREMADAMENTE PELIGROSO ⚠️
DELETE FROM users;
```

| Sin WHERE | Consecuencia |
|-----------|--------------|
| Elimina **TODOS** los registros de la tabla | Pérdida total de datos |
| No hay confirmación | Silenciosamente catastrófico |
| Con auto-commit activado | ¡Irreversible inmediatamente! |

> *"A todos los desarrolladores nos ha pasado. Terminamos ejecutando algún DELETE o UPDATE sin la cláusula WHERE propiamente."*

### Ejemplo de desastre

```sql
-- Tabla con 10,000 clientes
DELETE FROM clientes;  -- ← Olvidaste el WHERE

-- Resultado: 10,000 registros eliminados permanentemente
-- (a menos que tengas backup o transacción activa)
```

---

## Estrategias de Protección

### 1. Verificar con SELECT primero

```sql
-- Mal hábito
DELETE FROM users WHERE name = 'Pedro';  -- Confiando ciegamente

-- Buen hábito
SELECT * FROM users WHERE name = 'Pedro';  -- Verificar
DELETE FROM users WHERE name = 'Pedro';    -- Ejecutar
```

### 2. Desactivar auto-commit en producción

| Configuración | Comportamiento | Riesgo |
|---------------|----------------|--------|
| **Auto-commit ON** | Cada comando se guarda inmediatamente | Alto (no hay vuelta atrás) |
| **Auto-commit OFF** | Los cambios requieren `COMMIT` explícito | Bajo (puedes hacer `ROLLBACK`) |

### 3. Usar transacciones explícitas

```sql
BEGIN;  -- Iniciar transacción

DELETE FROM users WHERE name = 'Pedro';

-- Verificar el resultado
SELECT * FROM users;

-- Si está bien:
COMMIT;

-- Si algo salió mal:
ROLLBACK;  -- Revertir TODO
```

> **Tip del instructor:** "Si ustedes pueden, trabajando con bases de datos reales, asegúrense de que el auto-commit no esté activado. Si pueden, desactívenlo. Háganlo manualmente: si quiero hacer el COMMIT de los cambios o quiero hacer el ROLLBACK."

---

## Destrucción de Tablas: DROP vs TRUNCATE

### Comparativa rápida

| Característica | `DROP TABLE` | `TRUNCATE TABLE` |
|----------------|--------------|------------------|
| **Elimina datos** | ✅ Sí | ✅ Sí |
| **Elimina estructura** | ✅ Sí (la tabla deja de existir) | ❌ No (la tabla sigue existiendo) |
| **Puede deshacerse (ROLLBACK)** | Depende (en transacción, sí en PostgreSQL) | Depende (en transacción, sí) |
| **Velocidad en tablas grandes** | Rápida | Muy rápida |
| **Dispara triggers DELETE** | No | No (en PostgreSQL por defecto) |
| **Resetea secuencias (SERIAL)** | N/A (la tabla desaparece) | Sí |

---

## DROP TABLE: Destrucción Total

### Sintaxis

```sql
DROP TABLE nombre_tabla;
```

### ¿Qué hace?

| Aspecto | Resultado |
|---------|-----------|
| **Estructura** | ❌ Eliminada (la tabla ya no existe) |
| **Datos** | ❌ Eliminados permanentemente |
| **Índices** | ❌ Eliminados |
| **Restricciones** | ❌ Eliminadas |
| **Recuperación** | Solo con backup o transacción activa |

### Ejemplo

```sql
-- La tabla "users" existe
DROP TABLE users;
-- Mensaje: "DROP TABLE"

-- Intentar consultar la tabla
SELECT * FROM users;
-- ERROR: relation "users" does not exist
```

### ¿Cuándo usar DROP?

| Situación | ¿Usar DROP? |
|-----------|-------------|
| Tabla temporal que ya no necesitas | ✅ Sí |
| Tabla mal diseñada, quieres empezar de cero | ✅ Sí |
| Limpiar espacio en disco | ✅ Sí |
| Tabla con datos que podrías necesitar después | ❌ No (usa TRUNCATE o DELETE) |

> **Tip del instructor:** "Si ustedes quieren mandar a la chingada la tabla porque estaba mal construida o era temporal, usen DROP."

---

## TRUNCATE TABLE: Vaciar pero Mantener Estructura

### Sintaxis

```sql
TRUNCATE TABLE nombre_tabla;
```

### ¿Qué hace?

| Aspecto | Resultado |
|---------|-----------|
| **Estructura** | ✅ Preservada (la tabla sigue existiendo) |
| **Datos** | ❌ Todos eliminados |
| **Índices** | ✅ Preservados (pero vacíos) |
| **Restricciones** | ✅ Preservadas |
| **Auto-incremento (SERIAL)** | ❌ Reiniciado a 1 |

### Demostración paso a paso

```sql
-- 1. Crear tabla e insertar datos
CREATE TABLE users (id SERIAL PRIMARY KEY, name VARCHAR(10));
INSERT INTO users (name) VALUES ('Fernando'), ('Melisa');

-- 2. Ver datos
SELECT * FROM users;
-- | id | name     |
-- | 1  | Fernando |
-- | 2  | Melisa   |

-- 3. TRUNCATE (vaciar)
TRUNCATE TABLE users;

-- 4. La tabla sigue existiendo, pero vacía
SELECT * FROM users;
-- | id | name |
-- (0 filas)

-- 5. Insertar nuevo registro
INSERT INTO users (name) VALUES ('Carlos');

-- 6. El id comenzó de nuevo en 1 (si TRUNCATE, no en 3)
SELECT * FROM users;
-- | id | name   |
-- | 1  | Carlos |
```

### Diferencia clave con DELETE

| Operación | Comportamiento con SERIAL | Velocidad |
|-----------|--------------------------|-----------|
| `DELETE FROM users` | No reinicia secuencia (próximo id = 3) | Lenta en tablas grandes |
| `TRUNCATE TABLE users` | Reinicia secuencia (próximo id = 1) | Muy rápida |

> **Tip PostgreSQL (DBA Senior):** `TRUNCATE` es mucho más rápido que `DELETE FROM tabla` porque no escanea fila por fila. Simplemente marca todo el almacenamiento de la tabla como vacío. En tablas con millones de filas, `DELETE` puede tomar minutos, `TRUNCATE` toma milisegundos.

---

## DROP vs TRUNCATE: Cuándo usar cada uno

| Necesidad | Comando | Explicación |
|-----------|---------|-------------|
| **No necesito más la tabla** | `DROP TABLE` | Eliminar completamente |
| **Necesito la tabla vacía** | `TRUNCATE TABLE` | Mantener estructura |
| **Necesito eliminar filas selectivas** | `DELETE FROM ... WHERE` | Eliminación condicional |
| **Necesito eliminar filas selectivas y rápido** | No hay alternativa directa | Usar `DELETE` con optimización |

### Analogía útil

| Comando | Analogía |
|---------|----------|
| `DELETE` | Borrar archivos uno por uno |
| `TRUNCATE` | Formatear el disco (estructura intacta) |
| `DROP` | Destruir el disco (eliminar partición) |

---

## Restricciones de Integridad Referencial

### ¿Qué pasa si una tabla tiene dependencias?

```sql
-- Ejemplo: tabla de pedidos depende de clientes
CREATE TABLE clientes (id SERIAL PRIMARY KEY, nombre VARCHAR(100));
CREATE TABLE pedidos (id SERIAL PRIMARY KEY, cliente_id INT REFERENCES clientes(id));
```

| Operación | Con dependencias | Resultado |
|-----------|------------------|-----------|
| `DROP TABLE clientes` | Otras tablas la referencian | ❌ ERROR: cannot drop because other objects depend on it |
| `TRUNCATE TABLE clientes` | Otras tablas tienen registros que la referencian | ❌ ERROR: cannot truncate because of foreign key |
| `DELETE FROM clientes` | Con `ON DELETE CASCADE` | ✅ Elimina en cascada |
| `DELETE FROM clientes` | Sin `ON DELETE CASCADE` | ❌ ERROR: foreign key violation |

> **Nota:** Por ahora no tienen relaciones, pero es importante saber que `DROP` y `TRUNCATE` pueden fallar si hay otras tablas dependientes.

---

## Flujo de Trabajo Seguro para DELETE

```
1. Iniciar transacción (auto-commit OFF o BEGIN)
                ↓
2. SELECT * FROM tabla WHERE condición (verificar)
                ↓
3. DELETE FROM tabla WHERE condición
                ↓
4. SELECT * FROM tabla WHERE condición (verificar resultado)
                ↓
        ¿Correcto?
        ↓         ↓
       Sí        No
        ↓         ↓
    COMMIT    ROLLBACK
```

---

## Comandos en Resumen

| Comando | Sintaxis | Efecto en datos | Efecto en estructura |
|---------|----------|-----------------|---------------------|
| **DELETE** | `DELETE FROM users WHERE name = 'Pedro'` | Elimina filas específicas | La tabla persiste |
| **TRUNCATE** | `TRUNCATE TABLE users` | Elimina TODAS las filas | La tabla persiste vacía |
| **DROP** | `DROP TABLE users` | Elimina TODAS las filas | La tabla deja de existir |

---

## Frases Clave del Instructor

> *"La buena práctica sería acostumbrarse a hacer el WHERE y mirar mediante un SELECT qué información es la que quieren eliminar."*

> *"A todos los desarrolladores nos ha pasado. Terminan ejecutando algún DELETE o UPDATE sin la cláusula WHERE."*

> *"Si ustedes quieren mandar a la chingada la tabla porque estaba mal construida o era temporal, usen DROP."*

> *"TRUNCATE: la tabla sigue existiendo, pero ya no hay ningún registro."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Comando DELETE** | `DELETE FROM tabla WHERE condición` |
| **Buena práctica** | Verificar con `SELECT` antes de eliminar |
| **Peligro principal** | Omitir `WHERE` → elimina TODOS los registros |
| **DROP TABLE** | Elimina tabla (estructura + datos) |
| **TRUNCATE TABLE** | Vacía tabla (solo datos, estructura persiste) |
| **Auto-commit** | Recomienda desactivar en producción |
| **Protección** | Transacciones explícitas (`BEGIN`/`COMMIT`/`ROLLBACK`) |
| **Próxima sesión** | Tarea práctica con datos de prueba |

---

> **Tip Final del DBA Senior:**
> 
> Los errores con `DELETE` y `UPDATE` sin `WHERE` son un **clásico**. No conozco un solo DBA o desarrollador que no haya tenido al menos un susto (o un desastre) por esto.
> 
> **Mis reglas inquebrantables:**
> 
> 1. **En producción, nunca ejecuto un `DELETE` o `UPDATE` sin transacción explícita** (`BEGIN;` antes, verificar, luego `COMMIT;`)
> 2. **Siempre escribo el `WHERE` primero**, incluso antes de terminar de escribir el comando
> 3. **Para borrar tablas completas, uso `TRUNCATE` si quiero la estructura** o `DROP` si no la necesito
> 4. **Nunca uso `DELETE FROM tabla` (sin WHERE) intencionalmente** — para eso está `TRUNCATE`
> 
> La próxima clase tendrán datos de prueba para practicar estos conceptos sin miedo. Aprovechen para cometer errores ahora, no cuando sea una base de datos de producción con datos reales.