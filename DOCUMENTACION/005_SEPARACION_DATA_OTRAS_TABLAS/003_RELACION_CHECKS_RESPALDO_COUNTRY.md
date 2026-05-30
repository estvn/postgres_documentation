# Preparación para Migración — Backup, Drop de CHECK y Copia de Seguridad

**Objetivos:**

- Comprender la importancia de hacer respaldos antes de modificar estructuras
- Crear una tabla de backup (copia estructural y de datos)
- Aprender a volcar datos masivos de una tabla a otra (`INSERT INTO ... SELECT *`)
- Eliminar CHECK constraints que interfieren con la migración
- Desarrollar un plan de desastre antes de operaciones críticas

---

## Advertencias Importantes (Desde la Experiencia)

### Antes de modificar tablas grandes

> *"Cuando ustedes vayan a hacer una modificación en una tabla grande (como la que vamos a hacer, prácticamente fonotómica), le voy a pedir dos cosas:"*

| Requisito | Explicación |
|-----------|-------------|
| **1. Respaldo** | Hablar con el administrador de BD y pedir un respaldo de la tabla a impactar |
| **2. Prueba en desarrollo** | Hacer el query en desarrollo/entorno de pruebas primero |
| **3. Plan de desastre** | Tener una forma de revertir si algo sale mal |

### La confianza es peligrosa

> *"Por más seguros que ustedes estén, por más veces que hayan hecho esto, no se confíen."*

| Error común | Consecuencia |
|-------------|--------------|
| Confiar en que el query está bien | Actualización masiva incorrecta |
| No hacer backup | Imposible revertir |
| Probar directamente en producción | Datos corruptos, downtime |

---

## Método 1: Respaldo mediante Exportación

### Opciones según el cliente visual

| Cliente | Método de backup |
|---------|------------------|
| **Table Plus** | Seleccionar filas → Export → CSV/SQL |
| **pgAdmin** | Herramienta de backup → Formato personalizado |
| **psql** | `pg_dump` comando |
| **DBeaver** | Exportar datos → SQL/CSV |

> *"No voy a hacer eso físicamente porque no es parte del curso, pero pueden explorarlo."*

---

## Método 2: Crear Tabla de Backup (Recomendado para este curso)

### Paso 1: Obtener el script de creación

En Table Plus/pgAdmin:

1. Hacer clic derecho en la tabla `country`
2. Seleccionar "Scripts" → "CREATE Script"
3. Copiar el SQL generado

**Script de creación de country (ejemplo):**

```sql
CREATE TABLE country (
    Code character(3) NOT NULL,
    Name text NOT NULL,
    Continent text NOT NULL,
    SurfaceArea double precision NOT NULL,
    Population integer NOT NULL,
    -- ... más columnas ...
    CONSTRAINT country_pkey PRIMARY KEY (Code)
);
```

### Paso 2: Modificar para crear tabla de backup

```sql
-- Cambiar el nombre de la tabla
CREATE TABLE country_backup (
    Code character(3) NOT NULL,
    Name text NOT NULL,
    Continent text NOT NULL,
    -- ... resto de columnas idénticas ...
    CONSTRAINT country_backup_pkey PRIMARY KEY (Code)
);
```

> *"Le voy a poner de nombre 'country_backup' o cualquier nombre que claramente se identifique que es un respaldo o una tabla temporal."*

### Paso 3: Volcar los datos (la tarea)

```sql
INSERT INTO country_backup
SELECT * FROM country;
```

### ¿Por qué funciona sin especificar columnas?

| Condición | Explicación |
|-----------|-------------|
| Mismo número de columnas | `country_backup` tiene las mismas columnas que `country` |
| Mismo orden de columnas | El `SELECT *` respeta el orden de definición |
| Mismos tipos de datos | Compatibles por definición |

> *"Si perfectamente ustedes especificaron cada uno de los campos, pero como los campos son los mismos, en la misma posición, básicamente eso era todo lo que había que hacer."*

---

## Verificación del Backup

```sql
-- Verificar cantidad de registros
SELECT COUNT(*) FROM country;        -- Debe coincidir
SELECT COUNT(*) FROM country_backup; -- con esto

-- Verificar datos de muestra
SELECT * FROM country WHERE Code = 'AFG';
SELECT * FROM country_backup WHERE Code = 'AFG';

-- Verificar integridad (opcional)
SELECT COUNT(*) FROM country c
FULL OUTER JOIN country_backup cb ON c.Code = cb.Code
WHERE c.Code IS NULL OR cb.Code IS NULL;
-- Debe devolver 0
```

---

## Eliminación del CHECK Constraint

### El obstáculo

La tabla `country` tiene un CHECK que impide valores no válidos en `Continent`:

```sql
-- CHECK existente
CONSTRAINT country_continent_check 
CHECK (Continent IN ('Asia', 'South America', ...))
```

**Problema:** Queremos cambiar `Continent` (texto) por `continent_id` (entero). El CHECK estorba.

### Método 1: DROP mediante SQL

```sql
-- Primero, identificar el nombre exacto del constraint
-- (usar mensaje de error o consultar pg_constraint)

-- Eliminar el CHECK
ALTER TABLE country DROP CONSTRAINT country_continent_check;
```

### Método 2: DROP mediante interfaz visual

1. Ir a estructura de tabla `country`
2. Buscar sección "Constraints" → "Check constraints"
3. Seleccionar `country_continent_check`
4. Eliminar (Drop)

### Verificar que el CHECK ya no existe

```sql
-- Intentar actualizar un continente a un valor numérico (temporalmente)
UPDATE country SET Continent = '1' WHERE Code = 'AFG';
-- Debe funcionar ahora

-- Revertir el cambio de prueba
UPDATE country SET Continent = 'Asia' WHERE Code = 'AFG';
```

> *"Con esto confirmamos que ya es posible hacer esta modificación."*

---

## Plan de Reversión (Si Algo Sale Mal)

### Opción 1: Restaurar desde backup

```sql
-- 1. Vaciar la tabla original
TRUNCATE country;

-- 2. Restaurar desde backup
INSERT INTO country
SELECT * FROM country_backup;

-- 3. Verificar
SELECT COUNT(*) FROM country;
```

### Opción 2: Recrear tabla desde backup

```sql
-- 1. Eliminar tabla original
DROP TABLE country;

-- 2. Renombrar backup
ALTER TABLE country_backup RENAME TO country;

-- 3. Recrear constraints (PK, FK, CHECKs)
-- ... (según sea necesario)
```

### Opción 3: Transacción (si se hace todo en una)

```sql
BEGIN;

-- Todas las operaciones de migración
-- ...

-- Verificar que todo está bien
SELECT COUNT(*) FROM country WHERE continent_id IS NULL; -- debe ser 0

-- Si está bien:
COMMIT;

-- Si está mal:
ROLLBACK;
```

---

## Flujo Completo de Preparación

| Paso | Acción | Comando |
|------|--------|---------|
| 1 | **Backup** | Crear `country_backup` y volcar datos |
| 2 | **Verificar backup** | `SELECT COUNT(*) FROM country_backup` |
| 3 | **Eliminar CHECK** | `ALTER TABLE country DROP CONSTRAINT country_continent_check` |
| 4 | **Probar cambio** | `UPDATE country SET Continent = '1' WHERE Code = 'AFG'` |
| 5 | **Revertir prueba** | `UPDATE country SET Continent = 'Asia' WHERE Code = 'AFG'` |

---

## Frases Clave del Instructor

> *"Por más seguros que ustedes estén, por más veces que hayan hecho esto, no se confíen."*

> *"Siempre tengan un plan de desastre. En el caso de que el query esté totalmente malo y haga un desastre, deben tener una forma de revertirlo."*

> *"Si algo sale terriblemente mal, ustedes pueden hacer el volcado inverso."*

> *"Trabajen en desarrollo, hagan el query, y una vez estén seguros, ya lo pueden pasar a producción. Pero de nuevo, con un respaldo."*

> *"Con esto confirmamos que ya es posible hacer esta modificación."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Backup estructural** | `CREATE TABLE country_backup (LIKE country INCLUDING ALL)` (alternativa) |
| **Backup de datos** | `INSERT INTO country_backup SELECT * FROM country` |
| **Eliminar CHECK** | `ALTER TABLE country DROP CONSTRAINT country_continent_check` |
| **Plan de desastre** | Tener forma de revertir (backup + transacción) |
| **Próximo paso** | Agregar columna `continent_id` y migrar datos |

---

> **Tip Final del DBA Senior:**
>
> Las advertencias del instructor son **oro puro**. He visto desastres en producción por no hacer backup o por confiar demasiado.
>
> **Mi checklist antes de cualquier cambio estructural:**
>
> ```sql
> -- 1. Crear tabla de backup (estructura + datos)
> CREATE TABLE country_backup AS TABLE country;  -- PostgreSQL atajo!
> 
> -- 2. Verificar el backup
> SELECT COUNT(*) FROM country_backup;
> 
> -- 3. Hacer cambios dentro de una transacción
> BEGIN;
>   -- migración...
>   -- verificar...
> COMMIT; -- o ROLLBACK;
> 
> -- 4. Mantener el backup por unos días
> -- antes de eliminarlo
> ```
>
> **Atajo de PostgreSQL útil:**
> ```sql
> -- Crear tabla copia con todos los datos
> CREATE TABLE country_backup AS TABLE country;
> 
> -- Crear tabla copia SOLO estructura
> CREATE TABLE country_backup AS TABLE country WITH NO DATA;
> ```
>
> **Sobre el CHECK:** Es buena práctica eliminarlo antes de migrar. Una vez que la migración esté completa y la columna `Continent` sea eliminada, el CHECK ya no tiene sentido.
>
> **Próxima clase:** Agregar `continent_id` a `country`, actualizar con los valores correctos desde la tabla `continent`, y crear la Foreign Key. ¡La normalización está casi completa!