# Migración Masiva de Datos — Actualización de Continentes con Subquery

**Objetivos:**

- Aplicar el principio de verificar con `SELECT` antes de ejecutar `UPDATE`
- Utilizar subqueries para obtener el ID del continente correspondiente
- Actualizar masivamente la columna `Continent` (cambiando texto a código numérico)
- Comprender el uso de alias en tablas (`A`, `B`) para claridad en consultas
- Preparar el terreno para cambiar el tipo de dato y establecer la Foreign Key

---

## Principio de Seguridad: SELECT Antes de UPDATE

### La regla de oro

> *"Antes de hacer un UPDATE, asegúrate de hacer primero un SELECT que te asegure de que estás por lo menos medio seguro de lo que estás haciendo."*

### Verificación con SELECT

```sql
SELECT 
    A.Name, 
    A.Continent,
    (SELECT code FROM continent WHERE name = A.Continent) AS continent_code
FROM country AS A;
```

**Resultado esperado:**

| Name | Continent | continent_code |
|------|-----------|----------------|
| Afghanistan | Asia | 3 |
| Albania | Europe | 4 |
| Algeria | Africa | 1 |
| ... | ... | ... |

> *"Esto es la verificación de que todo está bien. Por cada continente, obtenemos el código correspondiente de la tabla continent."*

---

## Uso de Alias en Tablas

### Sintaxis

```sql
SELECT columna FROM tabla AS alias;
```

### Ejemplos

```sql
-- Alias con AS (explícito)
SELECT A.Name FROM country AS A;

-- Alias sin AS (implícito, también válido)
SELECT A.Name FROM country A;

-- Múltiples tablas en una consulta
SELECT A.Name, B.name 
FROM country AS A, continent AS B
WHERE B.name = A.Continent;
```

### Preferencia del instructor

> *"A mí me gusta ponerle A, B o C porque es más fácil mentalmente saber que está la primera tabla, la segunda tabla."*

| Alias | Tabla |
|-------|-------|
| `A` | `country` (tabla principal) |
| `B` | `continent` (tabla de referencia) |

### Alternativa: Alias descriptivos

```sql
-- También válido, pero más verboso
SELECT C.Name, CT.name 
FROM country AS C, continent AS CT
WHERE CT.name = C.Continent;
```

---

## Subquery para Obtener el ID del Continente

### La subquery que devuelve un solo valor

```sql
SELECT code 
FROM continent 
WHERE name = A.Continent
```

**Requisito:** La subquery debe devolver **exactamente un valor**.

| Situación | Resultado |
|-----------|-----------|
| `WHERE name = 'Asia'` | ✅ 1 valor (3) |
| `WHERE name = 'Fake Continent'` | ✅ NULL (ninguno) |
| `WHERE name = 'America'` (si hubiera duplicados) | ❌ Error (múltiples) |

### Subquery con verificación completa

```sql
SELECT 
    A.Name AS country_name,
    A.Continent AS continent_text,
    (SELECT code FROM continent WHERE name = A.Continent) AS continent_code
FROM country AS A;
```

---

## El UPDATE Masivo

### Sintaxis completa

```sql
UPDATE country AS A
SET Continent = (
    SELECT code 
    FROM continent 
    WHERE name = A.Continent
);
```

### ¿Qué hace este UPDATE?

| Paso | Explicación |
|------|-------------|
| 1 | Para cada fila en `country` (alias A) |
| 2 | Ejecuta la subquery: busca en `continent` donde `name` = `A.Continent` |
| 3 | Toma el `code` (valor numérico) de ese continente |
| 4 | Asigna ese número a la columna `Continent` de `country` |

### Resultado esperado

```
UPDATE 229
```

Ahora la columna `Continent` contiene números (códigos) en lugar de texto.

### Verificar el resultado

```sql
SELECT Code, Name, Continent FROM country LIMIT 10;
```

**Antes de la migración:**

| Code | Name | Continent |
|------|------|-----------|
| AFG | Afghanistan | Asia |
| ALB | Albania | Europe |
| ... | ... | ... |

**Después de la migración:**

| Code | Name | Continent |
|------|------|-----------|
| AFG | Afghanistan | 3 |
| ALB | Albania | 4 |
| ... | ... | ... |

---

## Verificación Completa (Externa vs Interna)

### Confirmar que todos los códigos son correctos

```sql
SELECT 
    A.Code,
    A.Name,
    A.Continent AS new_code,
    B.name AS continent_name,
    B.code AS expected_code
FROM country AS A
JOIN continent AS B ON A.Continent = B.code
WHERE B.name != (SELECT name FROM continent WHERE code = A.Continent);
-- Esto no debería devolver filas si todo está bien
```

### Validación simplificada

```sql
-- Contar si hay algún código que no corresponda a un continente existente
SELECT COUNT(*) 
FROM country 
WHERE Continent NOT IN (SELECT code FROM continent);
-- Debe devolver 0
```

---

## Próximos Pasos (Después de este UPDATE)

### Estado actual

| Elemento | Estado |
|----------|--------|
| `country.Continent` | ✅ Contiene números (códigos) |
| Tipo de dato | ❌ Sigue siendo texto (`TEXT` o `VARCHAR`) |
| Foreign Key | ❌ No existe |

### Lo que falta

| Paso | Acción |
|------|--------|
| 1 | Cambiar tipo de dato de `Continent` a `INTEGER` |
| 2 | Crear Foreign Key a `continent(code)` |
| 3 | (Opcional) Renombrar columna a `continent_id` |
| 4 | Eliminar columna `Continent` (texto) si se renombra |

### Problema potencial

```sql
-- Intentar cambiar el tipo directamente
ALTER TABLE country 
ALTER COLUMN Continent TYPE INTEGER;
```

**Posible error:**
```
ERROR: column "Continent" cannot be cast automatically to type integer
HINT: Specify a USING expression to perform the conversion.
```

**Solución:** Usar `USING` con casteo.

```sql
ALTER TABLE country 
ALTER COLUMN Continent TYPE INTEGER 
USING Continent::integer;
```

---

## Resumen de la Migración (Hasta el Momento)

| Paso | Comando | Estado |
|------|---------|--------|
| 1 | Crear tabla `continent` | ✅ Completo |
| 2 | Migrar datos a `continent` | ✅ Completo |
| 3 | Backup de `country` | ✅ Completo |
| 4 | Eliminar CHECK constraint | ✅ Completo |
| 5 | Verificar con SELECT | ✅ Completo |
| 6 | UPDATE masivo con subquery | ✅ Completo |
| 7 | Cambiar tipo de dato | ⏳ Pendiente |
| 8 | Crear Foreign Key | ⏳ Pendiente |

---

## Frases Clave del Instructor

> *"Antes de hacer un UPDATE, asegúrate de hacer primero un SELECT que te asegure de que estás por lo menos medio seguro."*

> *"A mí me gusta ponerle A, B o C porque es más fácil mentalmente saber que está la primera tabla, la segunda tabla."*

> *"Esta es la verificación de que todo está bien. Por cada continente, obtenemos el código correspondiente."*

> *"Cuando ustedes vayan a hacer este tipo de actualizaciones, estén sumamente seguros. Por eso probamos la subquery."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Verificación pre-UPDATE** | `SELECT` con la misma lógica que el `UPDATE` |
| **Alias en tablas** | `FROM country AS A` (A, B, C o nombre completo) |
| **Subquery para UPDATE** | `SET col = (SELECT valor FROM otra WHERE condición)` |
| **UPDATE masivo** | Actualizó 229 registros en `country` |
| **Resultado** | `Continent` ahora contiene códigos numéricos (3, 4, 5, etc.) |
| **Próximo paso** | Cambiar tipo de dato a INTEGER y crear FK |

---

> **Tip Final del DBA Senior:**
>
> La técnica de verificar con `SELECT` antes del `UPDATE` es mi regla número uno. Nunca ejecuto un `UPDATE` masivo sin antes ver qué voy a modificar.
>
> **Mi flujo de trabajo para este tipo de migración:**
>
> ```sql
> -- 1. Ver datos fuente y destino
> SELECT DISTINCT Continent FROM country;
> SELECT * FROM continent;
> 
> -- 2. Ver qué mapeo se va a aplicar
> SELECT DISTINCT A.Continent, B.code, B.name
> FROM country A
> LEFT JOIN continent B ON A.Continent = B.name;
> 
> -- 3. Contar cuántas filas se actualizarán
> SELECT COUNT(*) FROM country;  -- total = 229
> 
> -- 4. BEGIN (transacción)
> BEGIN;
> 
> -- 5. Ejecutar UPDATE
> UPDATE country AS A
> SET Continent = (SELECT code FROM continent WHERE name = A.Continent);
> 
> -- 6. Verificar resultado
> SELECT Code, Name, Continent FROM country LIMIT 10;
> 
> -- 7. Si todo bien:
> COMMIT;
> -- Si algo mal:
> ROLLBACK;
> ```
>
> **Diferencia clave entre JOIN y subquery para UPDATE:** El instructor usó subquery para no tener que introducir `JOIN` todavía. En la práctica, `UPDATE ... FROM ... WHERE` es más eficiente, pero la subquery es más fácil de entender conceptualmente.
>
> **Próxima clase:** Cambio de tipo de dato y creación de la Foreign Key. ¡La normalización de continentes estará completa!