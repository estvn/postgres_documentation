# Índices Compuestos Únicos y Resolución de Duplicados

**Objetivos:**

- Analizar qué combinaciones de columnas son candidatas a índice único
- Identificar duplicados que impiden crear un índice único compuesto
- Resolver conflictos de duplicados mediante actualización de datos
- Crear un índice único compuesto en múltiples columnas
- Practicar la creación de índices no únicos como tarea

---

## Análisis de la Tabla `city`

### Estructura de la tabla

| Columna | Descripción | ¿Única? |
|---------|-------------|---------|
| `ID` | Identificador numérico | ✅ Sí (PK implícita) |
| `Name` | Nombre de la ciudad | ❌ No (ej. "Santa Cruz" en múltiples países) |
| `CountryCode` | Código de país (FK a country) | ❌ No |
| `District` | Distrito/región/provincia | ❌ No |
| `Population` | Población | ❌ No |

### ¿Qué índice único podríamos crear?

> *"Lo que sí podríamos considerar único sería la combinación entre el nombre, el country code y el distrito."*

| Combinación | ¿Suficientemente única? |
|-------------|------------------------|
| `Name` solo | ❌ No (mismos nombres en diferentes países) |
| `Name + CountryCode` | ⚠️ Casi, pero podría haber dos ciudades iguales en mismo país |
| `Name + CountryCode + District` | ✅ Muy probablemente única |

**Razonamiento:**
> *"Es muy difícil que tengamos dos Azcapotzalco dentro del mismo México City. La gente se confundiría."*

---

## Creación de Índice Único Compuesto

### Sintaxis

```sql
CREATE UNIQUE INDEX idx_unique_city_name_country_district 
ON city (Name, CountryCode, District);
```

### Orden de columnas en índice compuesto

| Orden | Mejor para consultas como... |
|-------|------------------------------|
| `(Name, CountryCode, District)` | `WHERE Name = 'X'` o `Name = 'X' AND CountryCode = 'Y'` |
| `(CountryCode, Name, District)` | `WHERE CountryCode = 'X'` o filtros por país |

> *"El orden importa para el rendimiento. Pon primero la columna que más se filtra."*

---

## El Problema: Duplicados en la Combinación

### Intento fallido

```sql
CREATE UNIQUE INDEX idx_unique_city_name_country_district 
ON city (Name, CountryCode, District);
```

**Mensaje de error:**
```
ERROR: could not create unique index "idx_unique_city_name_country_district"
DETAIL: Key (Name, CountryCode, District) = (Jinshu, CHN, Sichuan) is duplicated.
```

### Identificar los duplicados

```sql
SELECT Name, CountryCode, District, Population, ID
FROM city 
WHERE Name = 'Jinshu' 
  AND CountryCode = 'CHN' 
  AND District = 'Sichuan';
```

**Resultado:**

| Name | CountryCode | District | Population | ID |
|------|-------------|----------|------------|-----|
| Jinshu | CHN | Sichuan | 57000 | 1234 |
| Jinshu | CHN | Sichuan | 95000 | 5678 |

> *"Tenemos dos ciudades con el mismo nombre en el mismo país y en el mismo distrito. Esto es algo extraño."*

---

## Resolución del Conflicto

### Opciones para resolver

| Opción | Acción | Cuándo usar |
|--------|--------|-------------|
| **Modificar datos** | Cambiar nombre de uno (ej. "Jinshu Old") | Cuando los datos son incorrectos o pueden diferenciarse |
| **Eliminar duplicado** | `DELETE` del registro redundante | Cuando es un error claro |
| **No crear índice único** | Usar índice no único en su lugar | Cuando los duplicados son válidos |

### Solución aplicada

```sql
-- Actualizar uno de los duplicados para hacer la combinación única
UPDATE city 
SET Name = 'Jinshu Old' 
WHERE Name = 'Jinshu' 
  AND CountryCode = 'CHN' 
  AND District = 'Sichuan'
  AND Population = 57000;  -- o por ID

-- Confirmar COMMIT (en Table Plus: Ctrl+S / Cmd+S)
```

### Reintentar creación del índice

```sql
CREATE UNIQUE INDEX idx_unique_city_name_country_district 
ON city (Name, CountryCode, District);
```

**Resultado:** `CREATE INDEX` (éxito)

---

## Verificación del Índice Creado

### En la estructura de la tabla

1. Refrescar vista de la tabla `city` (`Ctrl+R` / `Cmd+R`)
2. Buscar en sección "Indexes"

| Index name | Type | Columns |
|------------|------|---------|
| idx_unique_city_name_country_district | UNIQUE | Name, CountryCode, District |

### Verificación con consulta

```sql
-- Intentar insertar un duplicado (debe fallar)
INSERT INTO city (Name, CountryCode, District, Population)
VALUES ('Jinshu', 'CHN', 'Sichuan', 60000);
```

**Resultado esperado:** Error de violación de índice único.

---

## Tarea del Instructor

### Enunciado

> *"Creen otro índice que no sea único en la columna District. Eso va a ayudar a poder hacer queries más rápidos por distrito."*

### Solución esperada

```sql
CREATE INDEX idx_city_district ON city (District);
```

### Verificación

```sql
-- Verificar que el índice se creó
SELECT indexname, indexdef 
FROM pg_indexes 
WHERE tablename = 'city' 
  AND indexname = 'idx_city_district';
```

---

## Consideraciones sobre Creación de Índices en Producción

### Proceso bloqueante

> *"La creación de un índice es un proceso bloqueante. Mientras está creando el índice, no van a poder hacer otro tipo de commits en la tabla."*

| Situación | Consecuencia |
|-----------|--------------|
| `CREATE INDEX` en tabla grande | Bloquea escrituras (INSERT, UPDATE, DELETE) |
| Tabla de millones de filas | Puede tomar minutos u horas |
| Horario pico | Impacto en usuarios |

### Mejores prácticas

| Práctica | Explicación |
|----------|-------------|
| **Crear índices al inicio** | Antes de que la tabla tenga muchos datos |
| **Usar `CONCURRENTLY` en PostgreSQL** | `CREATE INDEX CONCURRENTLY` no bloquea escrituras |
| **Programar en horas de baja actividad** | Fin de semana, madrugada |
| **Probar en entorno de desarrollo** | Calcular tiempo antes de producción |

### Índice concurrente (PostgreSQL avanzado)

```sql
-- No bloquea escrituras (pero toma más tiempo)
CREATE INDEX CONCURRENTLY idx_city_district ON city (District);
```

---

## Nomenclatura Sugerida para Índices

| Tipo de índice | Prefijo | Ejemplo |
|----------------|---------|---------|
| Índice único | `idx_unique_` | `idx_unique_city_name_country_district` |
| Índice único compuesto | `idx_unique_` + columnas | `idx_unique_city_name_country_district` |
| Índice no único | `idx_` | `idx_city_district` |
| Índice en FK | `idx_fk_` | `idx_fk_city_countrycode` |

> *"Me gusta ponerle la palabra 'unique' para que claramente se vea que es único y luego la combinación de las columnas. Cuando dé un error, me va a decir exactamente cuál es."*

---

## Resumen de Índices Creados

### Tabla `country`

| Índice | Tipo | Columnas |
|--------|------|----------|
| `country_pkey` | PRIMARY KEY | Code |
| `idx_country_name` | UNIQUE | Country |
| `idx_country_continent` | (no único) | Continent |

### Tabla `city`

| Índice | Tipo | Columnas |
|--------|------|----------|
| (PK implícita) | PRIMARY KEY | ID |
| `idx_unique_city_name_country_district` | UNIQUE | Name, CountryCode, District |
| `idx_city_district` (tarea) | (no único) | District |

---

## Frases Clave del Instructor

> *"Lo que sí podríamos considerar único sería la combinación entre el nombre, el country code y el distrito."*

> *"Es muy difícil que tengamos dos Azcapotzalco dentro del mismo México City."*

> *"Teníamos dos ciudades con el mismo nombre en el mismo país y en el mismo distrito. Esto es algo extraño."*

> *"La creación de un índice es un proceso bloqueante. Mientras está creando el índice, no van a poder hacer otro tipo de commits en la tabla."*

> *"Si la tabla es de miles de millones de registros, la creación de un índice puede demorar y también bloquea la base de datos."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Índice único compuesto** | `CREATE UNIQUE INDEX ... ON city (Name, CountryCode, District)` |
| **Problema encontrado** | Duplicado: Jinshu, CHN, Sichuan (2 registros) |
| **Solución** | Modificar datos (`UPDATE`) para resolver duplicado |
| **Índice no único (tarea)** | `CREATE INDEX idx_city_district ON city (District)` |
| **Creación bloqueante** | `CREATE INDEX` bloquea escrituras en la tabla |
| **Alternativa avanzada** | `CREATE INDEX CONCURRENTLY` (no bloquea, pero más lento) |
| **Próxima clase** | Creación de relaciones (FOREIGN KEY) entre tablas |

---

> **Tip Final del DBA Senior:**
>
> El índice único compuesto es una herramienta poderosa para mantener integridad de datos a nivel de aplicación.
>
> **Cuándo usar índice único compuesto:**
> ```sql
> -- Ejemplo: un usuario puede tener múltiples roles, pero no el mismo rol dos veces
> CREATE UNIQUE INDEX idx_user_roles_unique ON user_roles (user_id, role_id);
> 
> -- Ejemplo: una orden no puede tener el mismo producto dos veces
> CREATE UNIQUE INDEX idx_order_items_unique ON order_items (order_id, product_id);
> ```
>
> **Sobre la creación bloqueante:** En PostgreSQL, `CREATE INDEX` bloquea escrituras pero permite lecturas. Para tablas enormes en producción, uso `CREATE INDEX CONCURRENTLY`:
> ```sql
> -- Toma ~3 veces más tiempo, pero no bloquea
> CREATE INDEX CONCURRENTLY idx_city_district ON city (District);
> ```
>
> **Pero ojo:** `CONCURRENTLY` no se puede ejecutar dentro de una transacción y puede fallar si hay conflictos. Siempre probar en desarrollo primero.
>
> **Próxima clase:** `FOREIGN KEY` — la pieza final para relacionar `country`, `city` y `countrylanguage` con integridad referencial. Veremos `ON DELETE CASCADE`, `ON DELETE SET NULL` y cómo mantener la base de datos consistente.