# Migración de Continentes — Creación de Tabla Normalizada y Volcado Masivo de Datos

**Objetivos:**

- Crear una nueva tabla `continent` para normalizar la columna repetida
- Decidir la estructura de la tabla (tipos de datos, llaves, nulabilidad)
- Utilizar `INSERT INTO ... SELECT DISTINCT` para migrar datos de forma masiva
- Comprender por qué se debe eliminar el CHECK constraint antes de la migración
- Reflexionar sobre eliminación lógica (soft delete) vs eliminación física
- Mantener homogeneidad en nomenclatura de tablas y columnas

---

## ¿Por Qué Normalizar Continentes?

### Situación actual en `country`

| Problema | Explicación |
|----------|-------------|
| **Texto repetido** | 'Asia' aparece en todos los países asiáticos (muchas filas) |
| **Inconsistencia potencial** | Podría aparecer 'Asia', 'asia', 'ASIA' |
| **Difícil de actualizar** | Cambiar 'North America' requiere actualizar muchas filas |
| **Sin control central** | No hay una lista única de continentes válidos |

### ¿Es necesario normalizar?

> *"Los continentes es muy raro que cambien. No necesariamente es solo porque pueda o no pueda cambiar la condición para crear una tabla o no. Todo depende del requerimiento del software."*

| Argumento | ¿Normalizar? |
|-----------|--------------|
| "No cambia nunca" | Puede quedarse como texto |
| "Quiero integridad referencial" | ✅ Normalizar |
| "Quiero evitar 'Africa 2'" | ✅ Normalizar |
| "Es un prototipo rápido" | Puede quedarse como texto |

---

## Creación de la Tabla `continent`

### Decisión de nomenclatura

> *"Tratemos de mantener homogéneos los nombres de las tablas para que las personas cuando trabajen con esta base de datos siempre busquen de una manera similar."*

| Tabla existente | Nomenclatura |
|----------------|--------------|
| `country` | Singular |
| `city` | Singular |
| `countrylanguage` | Singular compuesto |
| **`continent`** | **Singular** (siguiendo el patrón) |

### Estructura de la tabla

```sql
CREATE TABLE continent (
    code SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);
```

### Desglose de decisiones

| Columna | Tipo | ¿Por qué? |
|---------|------|-----------|
| `code` | `SERIAL PRIMARY KEY` | Auto-incrementable, numérico, eficiente para FK |
| `name` | `TEXT NOT NULL UNIQUE` | Nombre del continente, obligatorio, único |

### Nota sobre el nombre de la PK

> *"Voy a cambiar el nombre de ID por 'code'. ¿Por qué? Porque ese es el nombre que se está usando en las demás tablas."*

Consistencia: `country.Code`, `city.ID` (diferente... pero mantenemos `code` para continente)

### Verificación de nulabilidad

> *"Si ustedes permiten basura, van a recibir basura. Hay que restringir todo lo más posible."*

| Restricción | Propósito |
|-------------|-----------|
| `NOT NULL` | Evitar continentes sin nombre |
| `UNIQUE` | Evitar duplicados ('Asia' no puede aparecer dos veces) |

---

## Preparación: Eliminar el CHECK Constraint

### ¿Por qué eliminar el CHECK?

El CHECK actual en `country.Continent` solo permite valores específicos:

```sql
-- CHECK existente
CONSTRAINT country_continent_check CHECK (
    Continent IN ('Asia', 'South America', 'North America', ...)
)
```

**Problema:** Cuando relacionemos con `continent`, ya no usaremos la columna `Continent` (texto), sino `continent_id` (FK). El CHECK estorbaría.

### Eliminar el CHECK

```sql
-- Ver nombre del constraint
SELECT conname FROM pg_constraint 
WHERE conrelid = 'country'::regclass AND contype = 'c' 
AND pg_get_constraintdef(oid) LIKE '%Continent%';

-- Eliminar (el nombre puede variar)
ALTER TABLE country DROP CONSTRAINT country_continent_check;
```

---

## Migración Masiva de Datos: INSERT INTO ... SELECT

### El método manual (tedioso)

```sql
-- ❌ Insertar uno por uno (no recomendado para muchos datos)
INSERT INTO continent (name) VALUES ('Africa');
INSERT INTO continent (name) VALUES ('Antarctica');
INSERT INTO continent (name) VALUES ('Asia');
INSERT INTO continent (name) VALUES ('Europe');
-- ... y así para cada continente
```

### El método inteligente (masivo)

```sql
-- ✅ Insertar todos los continentes distintos de country de una vez
INSERT INTO continent (name)
SELECT DISTINCT Continent 
FROM country
ORDER BY Continent;
```

### ¿Qué hace este comando?

| Parte | Explicación |
|-------|-------------|
| `INSERT INTO continent (name)` | Destino: columna `name` en tabla `continent` |
| `SELECT DISTINCT Continent` | Fuente: valores únicos de la columna `Continent` |
| `FROM country` | De la tabla `country` |
| `ORDER BY Continent` | Opcional: ordenar antes de insertar |

### Resultado

```
INSERT 0 8
```

| code | name |
|------|------|
| 1 | Africa |
| 2 | Antarctica |
| 3 | Asia |
| 4 | Europe |
| 5 | North America |
| 6 | Oceania |
| 7 | South America |
| 8 | Central America |

---

## Reflexión: IDs No Consecutivos y Soft Delete

### ¿Qué pasa si borramos un continente?

```sql
-- Si eliminamos 'Central America' (code = 8)
DELETE FROM continent WHERE name = 'Central America';
```

| Problema | Consecuencia |
|----------|--------------|
| ID 8 ya no existe | Secuencia 1,2,3,4,5,6,7,9... |
| Países con `continent_id = 8` | Quedarían huérfanos (violaría FK si existe) |

### Solución: Soft Delete (eliminación lógica)

```sql
-- En lugar de borrar, agregamos una columna 'active'
ALTER TABLE continent ADD COLUMN active BOOLEAN DEFAULT TRUE;

-- "Eliminar" lógicamente
UPDATE continent SET active = FALSE WHERE name = 'Central America';

-- En consultas, filtrar
SELECT * FROM continent WHERE active = TRUE;
```

> *"Antes se borraba más. Ahora es más común marcar como inactivo para que no se presten menos cual. Es preferible eso a borrar registros para mantener la integridad referencial."*

---

## Verificación de la Migración

### Consultar continentes insertados

```sql
SELECT * FROM continent ORDER BY code;
```

**Resultado esperado:**

| code | name |
|------|------|
| 1 | Africa |
| 2 | Antarctica |
| 3 | Asia |
| 4 | Europe |
| 5 | North America |
| 6 | Oceania |
| 7 | South America |
| 8 | Central America |

### Validar que todos los continentes de country están en continent

```sql
-- ¿Hay algún continente en country que NO esté en continent?
SELECT DISTINCT country.Continent 
FROM country 
WHERE country.Continent NOT IN (SELECT name FROM continent);
```

**Resultado:** 0 filas (si todo está bien)

---

## Próximos Pasos (Continuará en siguiente video)

| Paso | Acción |
|------|--------|
| 1 | ✅ Tabla `continent` creada |
| 2 | ✅ Datos migrados (INSERT INTO ... SELECT DISTINCT) |
| 3 | ⏳ Agregar `continent_id` a `country` |
| 4 | ⏳ Migrar datos: actualizar `continent_id` desde `continent.name` |
| 5 | ⏳ Crear Foreign Key |
| 6 | ⏳ Eliminar columna `Continent` vieja |
| 7 | ⏳ (Opcional) Hacer NOT NULL la nueva columna |

---

## Frases Clave del Instructor

> *"Los continentes es muy raro que cambien. No necesariamente es solo porque pueda o no pueda cambiar la condición para crear una tabla o no."*

> *"Si ustedes permiten basura, van a recibir basura. Hay que restringir todo lo más posible."*

> *"Tratemos de mantener homogéneos los nombres de las tablas para que las personas siempre busquen de una manera similar."*

> *"Miren qué genial esto: pueden hacer INSERT INTO continent y copiar el SELECT DISTINCT. Es el mismo query."*

> *"Antes se borraba más. Ahora es más común marcar como inactivo. Es preferible eso a borrar registros para mantener la integridad referencial."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Tabla creada** | `continent` (code SERIAL PK, name TEXT NOT NULL UNIQUE) |
| **CHECK a eliminar** | `country_continent_check` (estorba para la migración) |
| **Migración masiva** | `INSERT INTO continent (name) SELECT DISTINCT Continent FROM country` |
| **Datos migrados** | 8 continentes (incluyendo Central America) |
| **Soft delete** | Marcar como inactivo en lugar de borrar físicamente |
| **Próximo paso** | Relacionar `country` con `continent` mediante FK |

---

> **Tip Final del DBA Senior:**
>
> La normalización de continentes es un ejemplo clásico de refactorización de esquema. El patrón `INSERT INTO ... SELECT DISTINCT` es mi favorito para este tipo de migraciones.
>
> **Variantes útiles:**
> ```sql
> -- Si necesitas un código específico (no auto-generado)
> INSERT INTO continent (code, name)
> SELECT ROW_NUMBER() OVER (ORDER BY Continent), Continent
> FROM (SELECT DISTINCT Continent FROM country) AS distinct_continents;
> 
> -- Si quieres preservar el orden alfabético
> INSERT INTO continent (name)
> SELECT DISTINCT Continent FROM country ORDER BY Continent;
> ```
>
> **Sobre el CHECK:** Es importante eliminar constraints que dependen de la columna que vamos a eliminar. PostgreSQL no te dejará `DROP COLUMN` si hay dependencias (como CHECK, FK desde otras tablas, etc.). Siempre verificar:
> ```sql
> -- Ver dependencias antes de eliminar columna
> SELECT * FROM pg_constraint WHERE conkey::text LIKE '%position_de_Continent%';
> ```
>
> **Próxima clase:** Vamos a conectar `country` con `continent` usando FK, migrar los datos existentes, y finalmente eliminar la columna `Continent` redundante. ¡La base de datos se vuelve más robusta!