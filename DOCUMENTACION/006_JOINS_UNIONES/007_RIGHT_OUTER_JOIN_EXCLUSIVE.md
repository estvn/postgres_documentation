# LEFT EXCLUSIVE JOIN (Antijoin) — Encontrando Registros sin Relación

**Objetivos:**

- Comprender el concepto de LEFT EXCLUSIVE JOIN (Antijoin)
- Identificar registros en una tabla que no tienen correspondencia en otra
- Aplicar la condición `WHERE columna IS NULL` para filtrar no-relacionados
- Utilizar este patrón para auditoría de integridad referencial
- Resolver el caso práctico: continentes sin países asociados

---

## LEFT EXCLUSIVE JOIN (Antijoin)

### Definición

> *"LEFT OUTER JOIN con exclusión: quiero todos los registros de la tabla izquierda que NO existan en la tabla derecha."*

### Sintaxis

```sql
SELECT columnas
FROM tabla_izquierda A
LEFT JOIN tabla_derecha B ON A.llave = B.llave
WHERE B.llave IS NULL;
```

### ¿Qué hace?

| Componente | Función |
|------------|---------|
| `LEFT JOIN` | Trae todos los registros de A |
| `ON A.llave = B.llave` | Establece la relación |
| `WHERE B.llave IS NULL` | Filtra solo los que NO tienen match en B |

---

## El Problema: Continentes sin Países

### Situación

Hemos insertado continentes de prueba que no tienen países asociados:

| code | name |
|------|------|
| 9 | North Asia |
| 10 | Central Asia |
| 11 | South Asia |

**Queremos:** Un listado de todos los continentes que no tienen ningún país asociado.

### Resultado esperado

| continent_name |
|----------------|
| North Asia |
| Central Asia |
| South Asia |

---

## Solución con LEFT EXCLUSIVE JOIN

### Paso 1: LEFT JOIN normal (todos los continentes)

```sql
SELECT 
    B.name AS continent_name,
    A.Name AS country_name
FROM continent B
LEFT JOIN country A ON A.Continent = B.code;
```

**Resultado:**

| continent_name | country_name |
|----------------|--------------|
| Africa | Algeria |
| Africa | Angola |
| ... | ... |
| Asia | Afghanistan |
| ... | ... |
| North Asia | NULL |
| Central Asia | NULL |
| South Asia | NULL |

### Paso 2: Agregar exclusión (WHERE ... IS NULL)

```sql
SELECT 
    B.name AS continent_name
FROM continent B
LEFT JOIN country A ON A.Continent = B.code
WHERE A.Name IS NULL;
```

**Resultado:**

| continent_name |
|----------------|
| North Asia |
| Central Asia |
| South Asia |

> *"Necesitamos añadir la cláusula de exclusión: WHERE A.Code IS NULL (o cualquier columna de la tabla derecha que no pueda ser nula)."*

---

## ¿Por qué funciona?

### Explicación lógica

```
1. LEFT JOIN trae TODOS los continentes (tabla izquierda)
2. Para continentes SIN países → las columnas de country son NULL
3. WHERE A.Name IS NULL → filtra SOLO esos continentes
```

### Visualización

```
LEFT JOIN (todos los continentes)

┌────────────────┬─────────────┐
│ continent.name │ country.name│
├────────────────┼─────────────┤
│ Africa         │ Algeria     │
│ Africa         │ Angola      │
│ ...            │ ...         │
│ Asia           │ Afghanistan │
│ Asia           │ Armenia     │
│ North Asia     │ NULL        │ ← Nos interesa
│ Central Asia   │ NULL        │ ← Nos interesa
│ South Asia     │ NULL        │ ← Nos interesa
└────────────────┴─────────────┘

WHERE country.name IS NULL

┌────────────────┐
│ continent.name │
├────────────────┤
│ North Asia     │
│ Central Asia   │
│ South Asia     │
└────────────────┘
```

---

## Comparativa: LEFT JOIN vs LEFT EXCLUSIVE JOIN

| Tipo | Qué devuelve | Ejemplo |
|------|--------------|---------|
| **LEFT JOIN** | Todos los continentes (con países si existen) | Africa, Asia, North Asia, Central Asia... |
| **LEFT EXCLUSIVE** | Solo continentes SIN países | North Asia, Central Asia, South Asia |

### Código comparativo

```sql
-- LEFT JOIN (todos)
SELECT B.name, A.Name
FROM continent B
LEFT JOIN country A ON A.Continent = B.code;

-- LEFT EXCLUSIVE (solo sin países)
SELECT B.name
FROM continent B
LEFT JOIN country A ON A.Continent = B.code
WHERE A.Name IS NULL;
```

---

## Elegir la Columna Correcta para IS NULL

### ¿Qué columna usar en WHERE?

```sql
-- Todas estas funcionan (si la columna no puede ser NULL normalmente)
WHERE A.Code IS NULL
WHERE A.Name IS NULL
WHERE A.Continent IS NULL
```

### Recomendación

| Columna | ¿Por qué? |
|---------|-----------|
| `A.Code` (PK de country) | ✅ Nunca es NULL en country, ideal |
| `A.Name` | ✅ No puede ser NULL (NOT NULL constraint) |
| Cualquier columna NOT NULL | ✅ Seguro |

> *"Podemos usar A.Code IS NULL o cualquier columna de la tabla derecha que no pueda ser nula."*

---

## Casos de Uso Prácticos

### 1. Clientes que nunca han comprado

```sql
SELECT c.*
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;
```

### 2. Productos nunca vendidos

```sql
SELECT p.*
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
WHERE oi.id IS NULL;
```

### 3. Empleados sin departamento (FK nula)

```sql
SELECT e.*
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.id
WHERE d.id IS NULL;
```

### 4. Países sin ciudades (en nuestro dataset)

```sql
SELECT c.Name AS country_without_city
FROM country c
LEFT JOIN city ct ON c.Code = ct.CountryCode
WHERE ct.ID IS NULL;
```

---

## RIGHT EXCLUSIVE JOIN (el opuesto)

### Sintaxis

```sql
-- Mismo concepto, pero con RIGHT JOIN
SELECT columnas
FROM tabla_izquierda A
RIGHT JOIN tabla_derecha B ON A.llave = B.llave
WHERE A.llave IS NULL;
```

### Recomendación

> *En lugar de usar RIGHT EXCLUSIVE, es más legible invertir el orden de las tablas y usar LEFT EXCLUSIVE.*

```sql
-- En lugar de:
FROM A RIGHT JOIN B ON A.id = B.id WHERE A.id IS NULL

-- Preferir:
FROM B LEFT JOIN A ON B.id = A.id WHERE A.id IS NULL
```

---

## Tarea del Instructor (Resuelta)

### Enunciado

> *"Necesito que me hagan un listado de todos los continentes que no hay ningún país asociado a ellos. Usen LEFT OUTER JOIN con exclusión."*

### Solución

```sql
SELECT 
    B.name AS continent_sin_paises
FROM continent B
LEFT JOIN country A ON A.Continent = B.code
WHERE A.Code IS NULL
ORDER BY B.name;
```

**Resultado:**

| continent_sin_paises |
|----------------------|
| Central Asia |
| North Asia |
| South Asia |

> *"Sabemos que North Asia, Central Asia y South Asia no tienen ningún país asociado a ellos. Eso era todo lo que quería."*

---

## Frases Clave del Instructor

> *"LEFT OUTER JOIN con exclusión: quiero todos los registros de la tabla izquierda que NO existan en la tabla derecha."*

> *"Necesitamos añadir la cláusula de exclusión: WHERE A.Code IS NULL."*

> *"Podemos usar A.Code IS NULL o cualquier columna de la tabla derecha que no pueda ser nula."*

> *"Sabemos que North Asia, Central Asia y South Asia no tienen ningún país asociado a ellos. Eso era todo lo que quería."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **LEFT EXCLUSIVE JOIN** | LEFT JOIN + WHERE columna_derecha IS NULL |
| **Propósito** | Encontrar registros en A que NO están en B |
| **Caso práctico** | Continentes sin países asociados |
| **Columna para IS NULL** | Cualquier columna NOT NULL de la tabla derecha |
| **Resultado esperado** | North Asia, Central Asia, South Asia |
| **Uso típico** | Auditoría, limpieza de datos, integridad referencial |

---

> **Tip Final del DBA Senior:**
>
> El LEFT EXCLUSIVE JOIN es uno de los patrones más útiles que uso semanalmente.
>
> **Mis casos de uso frecuentes:**
>
> ```sql
> -- 1. Limpieza de datos: encontrar registros huérfanos
> SELECT * FROM orders o
> LEFT JOIN customers c ON o.customer_id = c.id
> WHERE c.id IS NULL;
> -- Órdenes sin cliente → posible error de datos
>
> -- 2. Auditoría: qué usuarios NO han iniciado sesión
> SELECT u.* FROM users u
> LEFT JOIN user_logins l ON u.id = l.user_id AND l.login_date > '2024-01-01'
> WHERE l.id IS NULL;
>
> -- 3. Migración: registros que faltan en el nuevo sistema
> SELECT old.* FROM legacy_users old
> LEFT JOIN new_users new ON old.email = new.email
> WHERE new.id IS NULL;
> ```
>
> **Diferencia clave con NOT IN:**
> ```sql
> -- Estas dos consultas NO son equivalentes si hay NULLs!
> SELECT * FROM continent WHERE code NOT IN (SELECT Continent FROM country);
> -- Si la subconsulta devuelve NULL, todo se vuelve NULL → 0 resultados
>
> -- LEFT EXCLUSIVE JOIN maneja NULLs correctamente
> SELECT B.* FROM continent B
> LEFT JOIN country A ON B.code = A.Continent
> WHERE A.Continent IS NULL;
> ```
>
> **Recomendación:** Siempre prefiero LEFT EXCLUSIVE JOIN sobre `NOT IN` o `NOT EXISTS` cuando necesito claridad y manejo correcto de NULLs.
>
> **Próxima clase:** Combinaremos múltiples JOINs en una sola consulta para responder preguntas complejas como "¿Qué idiomas se hablan en cada país de Asia?" o "¿Cuántas ciudades tiene cada país de Sudamérica?".