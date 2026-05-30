# FULL OUTER JOIN — Encontrando Registros No Relacionados en Ambas Tablas

**Objetivos:**

- Comprender el funcionamiento del `FULL OUTER JOIN`
- Identificar registros que no tienen correspondencia en ninguna de las dos tablas
- Diferenciar `FULL OUTER JOIN` de `INNER JOIN` y `LEFT JOIN`
- Aplicar `ORDER BY` para visualizar registros nulos al principio o al final
- Reconocer casos de uso prácticos (auditoría, migraciones, integridad referencial)

---

## Preparación: Creando Continentes "Huérfanos"

### Insertar continentes sin países asociados

```sql
-- Insertar continentes que NO tienen países en la tabla country
INSERT INTO continent (name) VALUES ('North Asia');
INSERT INTO continent (name) VALUES ('Central Asia');
INSERT INTO continent (name) VALUES ('South Asia');
```

**Resultado:**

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
| 9 | North Asia |
| 10 | Central Asia |
| 11 | South Asia |

> *"Yo sé que estos tres continentes no hay ningún país en la tabla Country que los utilice."*

---

## FULL OUTER JOIN: La Consulta Solicitada

### Objetivo del ejercicio

> *"Tomen Country como tabla A y Continent como tabla B. Hagan un FULL OUTER JOIN. Experimenten, miren los resultados, saquen sus conclusiones."*

### Consulta completa

```sql
SELECT 
    A.Name AS country_name,
    A.Continent AS continent_code,
    B.name AS continent_name
FROM country A
FULL OUTER JOIN continent B ON A.Continent = B.code
ORDER BY A.Name;
```

### Resultado esperado

| country_name | continent_code | continent_name |
|--------------|----------------|----------------|
| Afghanistan | 3 | Asia |
| Albania | 4 | Europe |
| ... | ... | ... |
| (null) | (null) | Central Asia |
| (null) | (null) | North Asia |
| (null) | (null) | South Asia |

> *"Si nos vamos al final de la tabla, vamos a ver que estamos trayendo los registros de la tabla B que no tienen match con la tabla A. Es decir, los continentes que no están siendo utilizados."*

---

## ¿Qué Muestra FULL OUTER JOIN?

### Representación visual

```
LEFT JOIN (solo A)           INNER JOIN (solo coincidencias)
┌─────────────────┐          ┌─────────────────┐
│ A   │ B         │          │ A   │ B         │
├─────┼─────┐     │          ├─────┼─────┐     │
│ a1  │ b1  │     │          │ a1  │ b1  │     │
│ a2  │ b2  │     │          │ a2  │ b2  │     │
│ a3  │ NULL│     │          └─────┴─────┘     │
│ NULL│ b4  │     │                            │
└─────┴─────┘     │          FULL OUTER JOIN
                  │          ┌─────────────────┐
RIGHT JOIN (solo B)          │ A   │ B         │
┌─────────────────┐          ├─────┼─────┐     │
│ A   │ B         │          │ a1  │ b1  │     │
├─────┼─────┐     │          │ a2  │ b2  │     │
│ a1  │ b1  │     │          │ a3  │ NULL│     │
│ a2  │ b2  │     │          │ NULL│ b3  │     │
│ NULL│ b3  │     │          │ NULL│ b4  │     │
└─────┴─────┘     │          └─────┴─────┘     │
```

### FULL OUTER JOIN = LEFT JOIN + RIGHT JOIN

| Tipo | Qué incluye |
|------|-------------|
| `INNER JOIN` | Solo lo que está en ambas |
| `LEFT JOIN` | Todo A + lo que coincide en B |
| `RIGHT JOIN` | Todo B + lo que coincide en A |
| **`FULL OUTER JOIN`** | **Todo A + Todo B** (coincidencias una sola vez) |

---

## Analizando los Resultados

### Tipos de filas en FULL OUTER JOIN

| Tipo de fila | `country_name` | `continent_name` | ¿Qué significa? |
|--------------|----------------|------------------|-----------------|
| **Match** | Afghanistan | Asia | País tiene continente válido |
| **Huérfano A** | País X | NULL | País tiene `continent_code` que no existe en `continent` |
| **Huérfano B** | NULL | North Asia | Continente que no tiene ningún país asignado |

### En nuestro ejemplo

| country_name | continent_name | Interpretación |
|--------------|----------------|----------------|
| Afghanistan | Asia | ✅ Match normal |
| (todos los países existentes) | (su continente) | ✅ 239 países con continente |
| NULL | North Asia | ⚠️ Continente sin países |
| NULL | Central Asia | ⚠️ Continente sin países |
| NULL | South Asia | ⚠️ Continente sin países |

> *"Esto es particularmente útil saber esa información. Qué registros de nuestra tabla B no están siendo usados."*

---

## Ordenando para Ver los Nulos

### Ver los "huérfanos" al inicio (NULLs primero)

```sql
SELECT 
    A.Name AS country_name,
    B.name AS continent_name
FROM country A
FULL OUTER JOIN continent B ON A.Continent = B.code
ORDER BY A.Name NULLS FIRST;
```

**Resultado:** Los continentes sin países aparecen primero.

### Ver los "huérfanos" al final (NULLs al final)

```sql
SELECT 
    A.Name AS country_name,
    B.name AS continent_name
FROM country A
FULL OUTER JOIN continent B ON A.Continent = B.code
ORDER BY A.Name NULLS LAST;
```

### Ordenar por el nombre del continente

```sql
SELECT 
    A.Name AS country_name,
    B.name AS continent_name
FROM country A
FULL OUTER JOIN continent B ON A.Continent = B.code
ORDER BY B.name NULLS LAST;
```

> *"Si ponen ORDER BY descendente, primero van los nulos y luego las Z. Bien interesante."*

---

## FULL OUTER JOIN con Filtro (Exclusivo)

### Encontrar registros que NO están en ninguna relación

```sql
-- Países sin continente + Continentes sin países
SELECT 
    A.Name AS country_name,
    B.name AS continent_name
FROM country A
FULL OUTER JOIN continent B ON A.Continent = B.code
WHERE A.Name IS NULL OR B.name IS NULL;
```

**Resultado:** Solo los huérfanos de ambas tablas.

| country_name | continent_name |
|--------------|----------------|
| NULL | North Asia |
| NULL | Central Asia |
| NULL | South Asia |

---

## FULL OUTER JOIN vs LEFT JOIN (para este caso)

### LEFT JOIN (solo muestra huérfanos de B si existen en A)

```sql
-- LEFT JOIN: No muestra continentes sin países
SELECT A.Name, B.name
FROM country A
LEFT JOIN continent B ON A.Continent = B.code;
-- Los continentes 'North Asia' etc. NO aparecen
```

### FULL OUTER JOIN (muestra todo)

```sql
-- FULL OUTER JOIN: Muestra continentes sin países
SELECT A.Name, B.name
FROM country A
FULL OUTER JOIN continent B ON A.Continent = B.code;
-- Aparecen todos los continentes, tengan o no países
```

---

## Casos de Uso Reales para FULL OUTER JOIN

| Escenario | FULL OUTER JOIN útil? | Explicación |
|-----------|---------------------|-------------|
| Comparar dos listas de clientes (Migración) | ✅ Sí | Ver qué clientes están en una tabla pero no en la otra |
| Conciliar inventario (sistema A vs sistema B) | ✅ Sí | Encontrar discrepancias entre dos sistemas |
| Auditoría de integridad referencial | ✅ Sí | Encontrar registros huérfanos en ambas direcciones |
| Reporte de "todos los países y todos los continentes" | ✅ Sí | Vista completa de ambas entidades |

### Ejemplo: Conciliar dos sistemas de usuarios

```sql
-- Usuarios en sistema legacy vs sistema nuevo
SELECT 
    l.user_id AS legacy_id,
    n.user_id AS new_id,
    l.name AS legacy_name,
    n.name AS new_name
FROM legacy_users l
FULL OUTER JOIN new_users n ON l.email = n.email
WHERE l.user_id IS NULL OR n.user_id IS NULL;
-- Usuarios que faltan en uno de los dos sistemas
```

---

## Conclusión del Instructor

> *"Esto es una forma rápida de saber qué registros de nuestra tabla no están siendo usados. Hay un montón de formas de hacer queries para saber qué registros no existen en una tabla o en la otra. En general, esto es bastante útil."*

---

## Frases Clave del Instructor

> *"Yo sé que estos tres continentes no hay ningún país en la tabla Country que los utilicen."*

> *"Si nos vamos al final de la tabla, vamos a ver que estamos trayendo los registros de la tabla B que no tienen match con la tabla A."*

> *"Esto es particularmente útil saber qué registros de nuestra tabla B no están siendo usados."*

> *"Si ponen ORDER BY descendente, primero van los nulos y luego las Z. Bien interesante."*

> *"Hay un montón de formas de hacer queries para saber qué registros no existen en una tabla o en la otra. Esto es bastante útil."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **FULL OUTER JOIN** | Combina LEFT JOIN + RIGHT JOIN (todo A y todo B) |
| **Registros en A sin B** | columnas de B = NULL |
| **Registros en B sin A** | columnas de A = NULL |
| **Caso de uso** | Encontrar registros no relacionados en ambas direcciones |
| **Ordenamiento** | `ORDER BY col NULLS FIRST/LAST` para controlar posición de nulos |
| **Tarea** | Experimentar con FULL OUTER JOIN y sacar conclusiones |

---

> **Tip Final del DBA Senior:**
>
> El `FULL OUTER JOIN` es el menos común de los JOINs estándar, pero es invaluable en ciertos escenarios.
>
> **Mi uso principal de FULL OUTER JOIN:**
>
> ```sql
> -- 1. Migración de datos: verificar que ambas tablas tienen los mismos registros
> SELECT 
>     COALESCE(a.id, b.id) AS id,
>     CASE WHEN a.id IS NULL THEN 'Solo en B' 
>          WHEN b.id IS NULL THEN 'Solo en A'
>          ELSE 'En ambas' END AS estado
> FROM tabla_a a
> FULL OUTER JOIN tabla_b b ON a.id = b.id;
> 
> -- 2. Auditoría de integridad referencial (en ambas direcciones)
> SELECT 
>     'País sin continente' AS tipo_problema,
>     c.Name AS entidad
> FROM country c
> LEFT JOIN continent ct ON c.Continent = ct.code
> WHERE ct.code IS NULL
> 
> UNION ALL
> 
> SELECT 
>     'Continente sin país' AS tipo_problema,
>     ct.name AS entidad
> FROM continent ct
> LEFT JOIN country c ON c.Continent = ct.code
> WHERE c.Code IS NULL;
> ```
>
> **Sobre la tarea:** El instructor quería que experimentaran y sacaran conclusiones. La principal lección es: `FULL OUTER JOIN` te da una vista completa de ambas tablas, mostrando explícitamente qué falta en cada lado.
>
> **Próxima clase:** LEFT EXCLUSIVE JOIN (Antijoin) — encontrar registros que están en una tabla pero NO en otra, una variante más común que `FULL OUTER JOIN`.