# Creación de Índices en PostgreSQL — Únicos y No Únicos

**Objetivos:**

- Identificar columnas candidatas para crear índices (búsquedas frecuentes)
- Diferenciar entre índices únicos y no únicos
- Comprender el impacto de los índices en el tamaño de la base de datos
- Crear índices con `CREATE INDEX` y `CREATE UNIQUE INDEX`
- Entender el concepto de índice compuesto (múltiples columnas)

---

## Identificando Columnas para Indexar

### Análisis de la tabla `country`

| Columna | ¿Se buscará frecuentemente? | ¿Única? | ¿Crear índice? |
|---------|----------------------------|---------|----------------|
| `Code` | ✅ Sí (identificador) | ✅ Sí | Ya es PK (índice automático) |
| `Country` | ✅ Sí (nombre del país) | ✅ Sí (asumimos) | ✅ Sí, índice único |
| `Continent` | ✅ Sí (filtros por continente) | ❌ No | ✅ Sí, índice no único |
| `Capital` | ⚠️ Posible | ❌ No | Opcional |
| `Population` | ⚠️ Posible | ❌ No | Opcional (si se filtra por rango) |

> *"El continente es algo que posiblemente me van a pedir: 'todos los países de Europa' o 'todos los países de África'."*

---

## Creación de Índice Único (Unique Index)

### ¿Cuándo usar índice único?

| Situación | ¿Índice único? |
|-----------|----------------|
| El campo debe ser único en toda la tabla | ✅ Sí |
| Queremos acelerar búsquedas por ese campo | ✅ Sí |
| El campo es candidato a llave primaria pero no lo es | ✅ Sí |

### Sintaxis

```sql
CREATE UNIQUE INDEX nombre_idx ON nombre_tabla (columna);
```

### Ejemplo: Índice único en `Country`

```sql
CREATE UNIQUE INDEX idx_country_name ON country (Country);
```

**¿Por qué único?**
> *"No estoy esperando tener dos países con el mismo nombre. Esto sería un índice en el cual van a haber únicos."*

### Nomenclatura recomendada

| Tipo de índice | Prefijo sugerido | Ejemplo |
|----------------|------------------|---------|
| Índice único | `idx_unique_` o `uq_` | `idx_unique_country_name` |
| Índice no único | `idx_` | `idx_country_continent` |
| Índice compuesto | Incluir ambas columnas | `idx_country_name_continent` |

---

## Creación de Índice No Único

### ¿Cuándo usar índice no único?

| Situación | ¿Índice no único? |
|-----------|-------------------|
| El campo puede tener duplicados | ✅ Sí |
| Se filtra frecuentemente por ese campo | ✅ Sí |
| Es una llave foránea (FK) | ✅ Sí (acelera JOINs) |

### Sintaxis

```sql
CREATE INDEX nombre_idx ON nombre_tabla (columna);
```

### Ejemplo: Índice en `Continent`

```sql
CREATE INDEX idx_country_continent ON country (Continent);
```

> *"Puedo tener más de un país en el mismo continente. Este sería un índice en el cual puedo tener duplicados."*

### Comparación de velocidad

| Tipo de índice | Velocidad de búsqueda | Espacio en disco |
|----------------|----------------------|------------------|
| **Índice único** | Muy rápida (se detiene al encontrar) | Menor (sabe que no hay más) |
| **Índice no único** | Rápida | Mayor (debe seguir buscando posibles duplicados) |

> *"Los índices únicos son más rápidos que los índices donde podemos tener más de un registro, pero ambos mejoran muchísimo la velocidad."*

---

## Índices Compuestos

### ¿Qué es un índice compuesto?

Un índice que incluye **dos o más columnas**.

### ¿Cuándo usar índice compuesto?

| Patrón de consulta | Índice recomendado |
|--------------------|-------------------|
| `WHERE Country = 'X' AND Continent = 'Y'` | `(Country, Continent)` |
| `WHERE Continent = 'Y' AND Country = 'X'` | `(Continent, Country)` (depende del orden) |
| `WHERE Continent = 'Y'` | `(Continent)` solo |

### Ejemplo: Índice compuesto único

```sql
CREATE UNIQUE INDEX idx_unique_country_continent 
ON country (Country, Continent);
```

**Significado:** No puede haber dos países con el mismo nombre **en el mismo continente**. Pero el mismo nombre puede existir en continentes diferentes (ej. "Santa Lucía" podría estar en Norteamérica y en África).

---

## Verificación de Índices Creados

### Ver índices en Table Plus / pgAdmin

1. Refrescar la estructura de la tabla (`Ctrl+R` / `Cmd+R`)
2. Buscar sección "Indexes"
3. Deberían aparecer:

| Index name | Index type | Columns |
|------------|------------|---------|
| country_pkey | PRIMARY KEY | Code |
| idx_country_name | UNIQUE | Country |
| idx_country_continent | (no unique) | Continent |

### Ver índices con SQL

```sql
SELECT 
    indexname, 
    indexdef 
FROM pg_indexes 
WHERE tablename = 'country'
ORDER BY indexname;
```

**Resultado esperado:**

| indexname | indexdef |
|-----------|----------|
| country_pkey | CREATE UNIQUE INDEX country_pkey ON country USING btree (Code) |
| idx_country_continent | CREATE INDEX idx_country_continent ON country USING btree (Continent) |
| idx_country_name | CREATE UNIQUE INDEX idx_country_name ON country USING btree (Country) |

---

## Medición del Impacto de Índices

### Sin índice (prueba conceptual)

```sql
-- Antes de crear el índice en Continent
EXPLAIN ANALYZE SELECT * FROM country WHERE Continent = 'Africa';
```

**Posible plan:** `Seq Scan` (lectura secuencial de toda la tabla)

### Con índice

```sql
-- Después de crear el índice
EXPLAIN ANALYZE SELECT * FROM country WHERE Continent = 'Africa';
```

**Plan esperado:** `Index Scan using idx_country_continent`

### Limitación del dataset pequeño

> *"Es difícil apreciar el beneficio en una base de datos tan pequeña. Aquí los tiempos son muy similares porque los registros son muy pocos."*

| Tamaño de tabla | Tiempo sin índice | Tiempo con índice | Diferencia |
|----------------|------------------|-------------------|------------|
| 1,000 filas | 1 ms | 0.5 ms | ❌ Poco perceptible |
| 1,000,000 filas | 2 segundos | 2 ms | ✅ Muy notable |
| 100,000,000 filas | 3 minutos | 10 ms | ✅ Crítica |

---

## Costos de los Índices

### Tamaño en disco

> *"Los índices toman cierto peso en la base de datos. Cuando hacen backups, los índices pueden causar ese incremento."*

| Tipo de índice | Tamaño relativo | Backups |
|----------------|----------------|---------|
| Sin índices | 1x | Más pequeños |
| Con índices | 1.5x - 3x | Más grandes |

### Tiempo de creación en tablas grandes

> *"Si tienen una tabla de miles de millones de registros y no crearon el índice cuando la tabla fue creada, aplicar el índice puede demorar su rato."*

**Comportamiento de `CREATE INDEX` en tabla grande:**
1. Escanea toda la tabla
2. Ordena los valores
3. Construye la estructura del índice
4. Escribe el índice en disco

**Tiempo estimado:**
- 1,000,000 filas: segundos a minutos
- 100,000,000 filas: horas

---

## Eliminación de Índices

### Sintaxis

```sql
DROP INDEX nombre_idx;
```

### Ejemplo

```sql
DROP INDEX idx_country_continent;
```

### ¿Cómo saber el nombre si no lo recuerdas?

```sql
-- Ver todos los índices de la tabla
SELECT indexname FROM pg_indexes WHERE tablename = 'country';
```

> *"Cuando lo quieran borrar, el nombre del índice es el que van a usar. No ocupan memorizarlo porque el mensaje de error les va a decir cuál es el constraint que está fallando."*

---

## Resumen de Comandos de Índices

| Operación | Comando |
|-----------|---------|
| Crear índice no único | `CREATE INDEX idx_name ON table (col);` |
| Crear índice único | `CREATE UNIQUE INDEX idx_name ON table (col);` |
| Crear índice compuesto | `CREATE INDEX idx_name ON table (col1, col2);` |
| Ver índices de tabla | `\d table` o consulta a `pg_indexes` |
| Eliminar índice | `DROP INDEX idx_name;` |
| Reconstruir índice | `REINDEX INDEX idx_name;` |

---

## Frases Clave del Instructor

> *"El continente es algo que posiblemente me van a pedir: 'todos los países de Europa' o 'todos los países de África'."*

> *"Los índices únicos son más rápidos que los índices donde podemos tener más de un registro, pero ambos mejoran muchísimo la velocidad."*

> *"Los índices toman cierto peso en la base de datos. Cuando hacen backups, los índices pueden causar ese incremento."*

> *"Si tienen una tabla de miles de millones de registros y no crearon el índice cuando la tabla fue creada, aplicar el índice puede demorar su rato."*

> *"Cuando lo quieran borrar, el nombre del índice es el que van a usar. No ocupan memorizarlo porque el mensaje de error les va a decir cuál es el constraint que está fallando."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Índice único** | `CREATE UNIQUE INDEX idx_country_name ON country (Country)` |
| **Índice no único** | `CREATE INDEX idx_country_continent ON country (Continent)` |
| **Rendimiento único** | Más rápido (se detiene al encontrar) |
| **Rendimiento no único** | Rápido (pero sigue buscando duplicados) |
| **Costo de índices** | Espacio en disco + tiempo en backups |
| **Creación en tabla grande** | Puede tomar horas |
| **Eliminación** | `DROP INDEX nombre_idx;` |
| **Próxima clase** | Tareas prácticas de índices y consultas |

---

> **Tip Final del DBA Senior:**
>
> Los índices son la herramienta más poderosa para el rendimiento de consultas, pero también la más malentendida.
>
> **Estrategia que uso en producción:**
>
> 1. **Índices automáticos (no pienso):**
>    - `PRIMARY KEY` → índice único automático
>    - `UNIQUE` constraint → índice único automático
>    - `FOREIGN KEY` → crear índice manualmente (acelera JOINs y mantenimiento)
>
> 2. **Índices basados en consultas reales:**
>    - Monitoreo con `pg_stat_statements`
>    - `EXPLAIN ANALYZE` para ver dónde hay `Seq Scan`
>    - Crear índices específicos para esas consultas
>
> 3. **Lo que NO indexar:**
>    - Columnas con muy pocos valores distintos (ej. `sexo`, `activo`)
>    - Tablas muy pequeñas (< 10,000 filas)
>    - Columnas que se actualizan muy frecuentemente
>
> **Ejemplo de índice compuesto bien pensado:**
> ```sql
> -- Consulta frecuente: países por continente ordenados por población
> CREATE INDEX idx_continent_population ON country (Continent, Population DESC);
> ```
>
> **Próxima clase:** Tareas prácticas para aplicar índices y analizar su impacto. También veremos cuándo **no** crear un índice.