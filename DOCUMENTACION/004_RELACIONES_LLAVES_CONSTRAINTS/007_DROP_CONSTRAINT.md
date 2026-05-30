# Gestión de Constraints CHECK — Eliminación (DROP) y Recuperación de Estructura

**Objetivos:**

- Aprender a eliminar (DROP) un constraint CHECK existente
- Identificar el nombre exacto de un constraint a partir de mensajes de error
- Recrear un CHECK con valores modificados o añadidos
- Utilizar las herramientas visuales para exportar la estructura de una tabla
- Comprender la importancia de guardar scripts de creación de tablas

---

## El Problema: Necesitamos Modificar un CHECK Existente

### Situación

Tenemos un CHECK en `Continent` que permite 7 valores:

```sql
CHECK (Continent IN ('Asia', 'South America', 'North America', 
                     'Oceania', 'Antarctica', 'Africa', 'Europe'))
```

**Nueva necesidad:** Permitir `'Central America'` para países como Costa Rica, Honduras, El Salvador, etc.

### ¿Por qué no podemos simplemente "editar"?

| Enfoque | ¿Funciona? | Explicación |
|---------|-----------|-------------|
| `ALTER TABLE ... ADD CHECK (...)` | ❌ No | El CHECK ya existe, no se pueden duplicar |
| Modificar visualmente desde interfaz | Depende | Algunas herramientas lo permiten, pero no es estándar |
| **DROP + ADD** | ✅ Sí | Eliminar el viejo y crear uno nuevo |

> *"Yo usualmente prefiero borrar el CHECK, el índice, y luego volverlo a crear."*

---

## Paso 1: Identificar el Nombre del Constraint

### Método 1: Desde el mensaje de error

Al intentar una actualización que viola el CHECK:

```sql
UPDATE country SET Continent = 'Central America' WHERE Code = 'CRI';
```

**Mensaje de error:**
```
ERROR: new row for relation "country" violates check constraint "country_continent_check"
DETAIL: Failing row contains (CRI, Costa Rica, Central America, ...)
```

> *"El nombre del constraint es lo que está entre comillas: country_continent_check"*

### Método 2: Consultar desde information_schema

```sql
SELECT 
    constraint_name, 
    constraint_type,
    check_clause
FROM information_schema.check_constraints
WHERE table_name = 'country';
```

### Método 3: Usar psql (si están en terminal)

```sql
\d country
```

---

## Paso 2: Eliminar (DROP) el CHECK Constraint

### Sintaxis

```sql
ALTER TABLE nombre_tabla 
DROP CONSTRAINT nombre_constraint;
```

### Ejemplo con country

```sql
ALTER TABLE country 
DROP CONSTRAINT "country_continent_check";
```

> **Importante:** Si el nombre tiene espacios o caracteres especiales, usar comillas dobles.

### ¿Qué pasa si el nombre tiene espacios?

```sql
-- ❌ Incorrecto (sin comillas, PostgreSQL interpreta como dos tokens)
DROP CONSTRAINT country continent check

-- ✅ Correcto (con comillas dobles)
DROP CONSTRAINT "country continent check"
```

---

## Paso 3: Recrear el CHECK con el Nuevo Valor

### CHECK actualizado

```sql
ALTER TABLE country 
ADD CHECK (Continent IN (
    'Asia', 
    'South America', 
    'North America', 
    'Oceania', 
    'Antarctica', 
    'Africa', 
    'Europe',
    'Central America'   -- ← Nuevo valor permitido
));
```

### Verificación

```sql
-- Probar la actualización que antes fallaba
UPDATE country SET Continent = 'Central America' WHERE Code = 'CRI';
-- Resultado: UPDATE 1 (éxito)
```

---

## El Desafío: Cuando No Recuerdas el CHECK Original

### Problema del mundo real

> *"En la vida real, cuando ya terminan la modificación, cierran el archivo, ni lo guardan. Al día siguiente les piden modificar un CHECK y ya no lo tienen a la mano."*

### Soluciones para recuperar la estructura

| Método | Cómo hacerlo | Utilidad |
|--------|--------------|----------|
| **Exportar desde cliente visual** | Botón derecho → Scripts → CREATE Script | ✅ Más fácil |
| **Consultar system catalogs** | `pg_get_constraintdef()` | ✅ Preciso |
| **Ver en estructura de tabla** | Interfaz visual → Constraints | ✅ Rápido |

---

## Exportando la Estructura de la Tabla (Table Plus)

### Paso a paso

1. **Hacer clic derecho** en la tabla `country`
2. **Seleccionar "Scripts"** o "Export DDL"
3. **Seleccionar "CREATE Script"** o similar
4. **Copiar el resultado**

**Ejemplo de script exportado:**

```sql
CREATE TABLE country (
    Code character(3) NOT NULL,
    Country text NOT NULL,
    Continent text NOT NULL,
    SurfaceArea double precision NOT NULL,
    Population integer NOT NULL,
    -- ... más columnas
    CONSTRAINT country_continent_check CHECK (
        (Continent = ANY (ARRAY['Asia'::text, 'South America'::text, 
         'North America'::text, 'Oceania'::text, 'Antarctica'::text, 
         'Africa'::text, 'Europe'::text]))
    ),
    CONSTRAINT country_surfacearea_check CHECK ((SurfaceArea >= 0::double precision))
);
```

> *"Ahí van los checks. Lo pueden copiar, poner en otro lugar, darle formato, pasarle beautify."*

---

## Comandos Útiles para Constraints

### Ver todos los constraints de una tabla

```sql
SELECT 
    conname AS constraint_name,
    contype AS constraint_type,
    pg_get_constraintdef(oid) AS definition
FROM pg_constraint 
WHERE conrelid = 'country'::regclass;
```

| constraint_name | constraint_type | definition |
|----------------|----------------|------------|
| country_pkey | p (primary key) | PRIMARY KEY (Code) |
| country_continent_check | c (check) | CHECK ((Continent)::text = ANY ...) |
| country_surfacearea_check | c (check) | CHECK ((SurfaceArea >= 0)) |

### Tipos de constraint (contype)

| Código | Tipo | Ejemplo |
|--------|------|---------|
| `p` | Primary Key | `PRIMARY KEY (id)` |
| `f` | Foreign Key | `FOREIGN KEY (dept_id) REFERENCES dept(id)` |
| `u` | Unique | `UNIQUE (email)` |
| `c` | Check | `CHECK (age >= 0)` |
| `t` | Trigger constraint | (avanzado) |

---

## Resolución Completa del Problema de Centroamérica

### Script completo

```sql
-- 1. Identificar el nombre del constraint (opcional)
-- Buscar en mensajes de error o consultar:

-- 2. Eliminar el CHECK existente
ALTER TABLE country 
DROP CONSTRAINT "country_continent_check";

-- 3. Recrear el CHECK con 'Central America'
ALTER TABLE country 
ADD CONSTRAINT country_continent_check 
CHECK (Continent IN (
    'Asia', 
    'South America', 
    'North America', 
    'Oceania', 
    'Antarctica', 
    'Africa', 
    'Europe',
    'Central America'
));

-- 4. Actualizar los países de Centroamérica
UPDATE country 
SET Continent = 'Central America' 
WHERE Code IN ('CRI', 'HND', 'NIC', 'SLV', 'GTM', 'BLZ', 'PAN');
```

---

## Frases Clave del Instructor

> *"Yo usualmente prefiero borrar el CHECK y luego volverlo a crear."*

> *"El nombre del constraint es esto que está entre comillas."*

> *"En la vida real, cuando terminan la modificación, cierran el archivo, no lo guardan. Al día siguiente ya no lo tienen a la mano."*

> *"Como decía mi papá: lo importante no es saber, sino saber quién sabe. O en este caso, saber dónde está."*

> *"Ya aprendimos una cosa nueva. Nos vemos en la próxima clase."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Problema** | Necesitamos añadir 'Central America' al CHECK de continentes |
| **Solución** | `DROP CONSTRAINT` + `ADD CHECK` |
| **Identificar constraint** | Desde mensaje de error o `pg_constraint` |
| **Comando DROP** | `ALTER TABLE country DROP CONSTRAINT "nombre"` |
| **Recrear CHECK** | `ALTER TABLE country ADD CHECK (Continent IN (...))` |
| **Recuperar estructura** | Exportar CREATE Script desde cliente visual |
| **Filosofía** | No memorizar todo, saber dónde encontrar la información |

---

> **Tip Final del DBA Senior:**
>
> Modificar constraints existentes es una tarea común en producción. Mi procedimiento estándar es:
>
> ```sql
> BEGIN;  -- Siempre en transacción
> 
> -- 1. Verificar el constraint actual
> SELECT pg_get_constraintdef(oid) FROM pg_constraint WHERE conname = 'country_continent_check';
> 
> -- 2. Eliminarlo
> ALTER TABLE country DROP CONSTRAINT country_continent_check;
> 
> -- 3. Crear el nuevo
> ALTER TABLE country ADD CONSTRAINT country_continent_check 
> CHECK (Continent IN ('Asia', 'South America', ..., 'Central America'));
> 
> -- 4. Probar con un UPDATE
> UPDATE country SET Continent = 'Central America' WHERE Code = 'CRI';
> 
> -- 5. Si todo bien:
> COMMIT;
> -- Si algo falla:
> ROLLBACK;
> ```
>
> **Sobre guardar scripts:** El instructor tiene toda la razón. Guarden sus scripts de creación de tablas en un repositorio (Git). No confíen solo en la base de datos. Cuando un compañero necesita entender la estructura, un archivo `.sql` es mucho más fácil de leer que navegar por constraints uno por uno.
>
> **Próxima clase:** Foreign Keys — cómo relacionar tablas entre sí y mantener integridad referencial.