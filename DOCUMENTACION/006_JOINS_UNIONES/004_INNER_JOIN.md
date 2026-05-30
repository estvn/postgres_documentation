# INNER JOIN vs WHERE JOIN — Comparativa y Tipos de JOINs

**Objetivos:**

- Diferenciar los tipos de JOIN: INNER, LEFT, RIGHT, FULL OUTER y sus variantes con exclusión
- Comprender la sintaxis del `INNER JOIN` explícito y por qué es preferible
- Identificar los casos de uso más comunes (inner join, left join, left exclusive join)
- Aprender a leer la documentación visual de JOINs (diagramas de Venn)
- Establecer buenas prácticas para consultas con múltiples tablas

---

## Tipos de JOINs: Resumen Visual

### Diagramas del PDF del instructor

```
INNER JOIN                      LEFT JOIN
┌─────────┐                     ┌─────────┐
│    ┌────┼────┐                │ ████████┼────┐
│    │████│    │                │ ████████│    │
│    └────┼────┘                │ ████████│    │
└─────────┘                     └─────────┴────┘
Solo coincidencias              Todo A + coincidencias de B

RIGHT JOIN                      FULL OUTER JOIN
┌─────────┐                     ┌─────────┐
│    ┌────┼────┐                │ ████████┼██████│
│    │    │████│                │ ████████┼██████│
│    └────┼────┘                │ ████████┼██████│
└─────────┘                     └─────────┴─────┘
Todo B + coincidencias de A     Todo A y todo B

LEFT EXCLUSIVE JOIN             RIGHT EXCLUSIVE JOIN
┌─────────┐                     ┌─────────┐
│ ████████┼────┐                │    ┌────┼██████│
│ ████████│    │                │    │    │██████│
│ ████████│    │                │    │    │██████│
└─────────┴────┘                └─────────┴─────┘
Solo A que NO están en B        Solo B que NO están en A

FULL EXCLUSIVE JOIN
┌─────────┐
│ ████████┼██████│
│ ████████┼██████│
│ ████████┼██████│
└─────────┴─────┘
A no B + B no A (excluyendo coincidencias)
```

---

## INNER JOIN (El más común)

### Definición

> *"INNER JOIN se asegura de que únicamente devolvamos la data que hay en relación entre la tabla A y B. Solo los registros en los cuales hay un match entre ellas dos, basado en la llave."*

### Sintaxis

```sql
SELECT columnas
FROM tablaA A
INNER JOIN tablaB B ON A.llave = B.llave;
```

### Ejemplo práctico

```sql
SELECT 
    A.Name AS country,
    B.name AS continent
FROM country A
INNER JOIN continent B ON A.Continent = B.code;
```

### ¿Qué devuelve?

| country | continent |
|---------|-----------|
| Afghanistan | Asia |
| Albania | Europe |
| Algeria | Africa |
| ... | ... |

**Solo países que tienen un `continent_id` válido que existe en `continent`.**

---

## LEFT JOIN (LEFT OUTER JOIN)

### Definición

> *"LEFT JOIN: vamos a ver todos los registros de A y los registros de A que coincidan con B."*

### Sintaxis

```sql
SELECT columnas
FROM tablaA A
LEFT JOIN tablaB B ON A.llave = B.llave;
```

### Caso de uso típico

> *"Si ustedes tuvieran países que no tienen relación con ningún continente (no tiene sentido), pero si quisieran ver todos los países, si existe el continente muestre el nombre, si no existe, aparecería NULL."*

### Ejemplo conceptual

```sql
-- Todos los países, tengan o no ciudades
SELECT 
    A.Name AS country,
    COUNT(C.ID) AS cantidad_ciudades
FROM country A
LEFT JOIN city C ON A.Code = C.CountryCode
GROUP BY A.Name;
```

| country | cantidad_ciudades |
|---------|-------------------|
| Afghanistan | 5 |
| Albania | 3 |
| (País sin ciudades) | 0 |

---

## LEFT EXCLUSIVE JOIN (Antijoin)

### Definición

> *"LEFT OUTER JOIN con exclusión: quiero todos los registros de A que NO existan en B."*

### Sintaxis

```sql
SELECT columnas
FROM tablaA A
LEFT JOIN tablaB B ON A.llave = B.llave
WHERE B.llave IS NULL;
```

### Caso de uso práctico

> *"Esto es particularmente útil. Por ejemplo, clientes que nunca han hecho órdenes."*

```sql
-- Países que no tienen ciudades
SELECT A.Name AS country
FROM country A
LEFT JOIN city C ON A.Code = C.CountryCode
WHERE C.ID IS NULL;
```

---

## RIGHT JOIN (RIGHT OUTER JOIN)

### Definición

> *"RIGHT JOIN es básicamente lo mismo que LEFT JOIN, solo que con la tabla B. Si te interesa más la tabla B, puedes usar LEFT JOIN y cambiar el orden de las tablas."*

### Sintaxis

```sql
-- Estas dos consultas son equivalentes:
FROM tableA A RIGHT JOIN tableB B ON A.id = B.id
FROM tableB B LEFT JOIN tableA A ON B.id = A.id
```

### Recomendación

> *"Técnicamente, si ustedes les interesa más la tabla B, perfectamente pueden sólo aprender LEFT JOIN y que la primera tabla sea la B. Es básicamente el mismo ejemplo que el anterior, solo que opuesto."*

**La mayoría de los desarrolladores prefieren `LEFT JOIN` por consistencia.**

---

## FULL OUTER JOIN

### Definición

> *"FULL OUTER JOIN: me interesan todos los resultados de la tabla A, todos los resultados de la tabla B. Si hay un match entre ellos, muestra esa data en común."*

### Sintaxis

```sql
SELECT columnas
FROM tablaA A
FULL OUTER JOIN tablaB B ON A.llave = B.llave;
```

### ¿Cuándo usar?

> *"Es muy raro que yo haya utilizado un FULL OUTER JOIN en la vida real. Pero puede que ustedes lo lleguen a implementar."*

**Ejemplo raro:** Comparar dos listas de usuarios de diferentes sistemas para ver coincidencias y discrepancias.

---

## FULL EXCLUSIVE JOIN

### Definición

> *"Todo A que no esté en B, más todo B que no esté en A. Excluyendo las coincidencias."*

### Sintaxis

```sql
SELECT columnas
FROM tablaA A
FULL OUTER JOIN tablaB B ON A.llave = B.llave
WHERE A.llave IS NULL OR B.llave IS NULL;
```

---

## Comparativa: INNER JOIN vs WHERE JOIN

### Los dos queries (mismo resultado)

```sql
-- JOIN implícito (WHERE) - NO recomendado
SELECT A.Name, B.name
FROM country A, continent B
WHERE A.Continent = B.code;

-- JOIN explícito (INNER JOIN) - RECOMENDADO
SELECT A.Name, B.name
FROM country A
INNER JOIN continent B ON A.Continent = B.code;
```

### Ventajas del INNER JOIN explícito

| Ventaja | Explicación |
|---------|-------------|
| **Condición obligatoria** | Si olvidas `ON`, el query falla (no producto cartesiano) |
| **Legibilidad** | La relación entre tablas es clara desde el inicio |
| **Mantenibilidad** | Las condiciones de JOIN están separadas de los filtros `WHERE` |
| **Estándar moderno** | SQL-92 vs SQL-86 (el `WHERE` join es obsoleto) |

### Lo que más vas a usar

> *"Usualmente, lo que más van a hacer es INNER JOIN, LEFT OUTER JOIN, o LEFT OUTER JOIN con exclusión. Esos son los que principalmente me quiero enfocar en esta sección."*

| Tipo de JOIN | Frecuencia de uso |
|--------------|------------------|
| `INNER JOIN` | 70% |
| `LEFT JOIN` | 25% |
| `LEFT EXCLUSIVE JOIN` | 4% |
| `RIGHT / FULL / FULL EXCLUSIVE` | 1% |

---

## Ejemplo Completo: INNER JOIN con country y continent

```sql
SELECT 
    A.Name AS country,
    B.name AS continent
FROM country A
INNER JOIN continent B ON A.Continent = B.code
ORDER BY B.name, A.Name;
```

### ¿Por qué funciona `JOIN` solo sin `INNER`?

```sql
-- También funciona (en PostgreSQL)
FROM country A
JOIN continent B ON A.Continent = B.code
```

> *"En Postgres, si solo ponen JOIN, también funciona. Pero prefiero poner INNER JOIN para ser más estándar con otros motores de base de datos (SQL Server, MySQL, Oracle)."*

---

## Resumen de Tipos de JOIN

| Tipo | Qué devuelve | Sintaxis clave |
|------|--------------|----------------|
| **INNER JOIN** | Solo coincidencias | `FROM A JOIN B ON A.id = B.id` |
| **LEFT JOIN** | Todo A + coincidencias B | `FROM A LEFT JOIN B ON A.id = B.id` |
| **RIGHT JOIN** | Todo B + coincidencias A | `FROM A RIGHT JOIN B ON A.id = B.id` |
| **FULL OUTER JOIN** | Todo A y todo B | `FROM A FULL OUTER JOIN B ON A.id = B.id` |
| **LEFT EXCLUSIVE** | Solo A que no están en B | `LEFT JOIN ... WHERE B.id IS NULL` |
| **RIGHT EXCLUSIVE** | Solo B que no están en A | `RIGHT JOIN ... WHERE A.id IS NULL` |
| **FULL EXCLUSIVE** | A no B + B no A | `FULL JOIN ... WHERE A.id IS NULL OR B.id IS NULL` |

---

## Frases Clave del Instructor

> *"INNER JOIN se asegura de que únicamente devolvamos la data que hay en relación entre la tabla A y B."*

> *"LEFT JOIN: vamos a ver todos los registros de A y los registros de A que coincidan con B."*

> *"LEFT OUTER JOIN con exclusión es particularmente útil. Por ejemplo, clientes que nunca han hecho órdenes."*

> *"RIGHT JOIN es básicamente lo mismo que LEFT JOIN, solo que con la tabla B."*

> *"Es muy raro que yo haya utilizado un FULL OUTER JOIN en la vida real."*

> *"Lo que más van a hacer es INNER JOIN, LEFT OUTER JOIN, o LEFT OUTER JOIN con exclusión."*

> *"Prefiero poner INNER JOIN para ser más estándar con otros motores de base de datos."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **INNER JOIN** | Solo registros con match en ambas tablas (70% de uso) |
| **LEFT JOIN** | Todos los registros de izquierda + matches de derecha |
| **RIGHT JOIN** | Todos los registros de derecha + matches de izquierda (evitar, usar LEFT) |
| **FULL OUTER JOIN** | Todos los registros de ambas tablas (uso raro) |
| **LEFT EXCLUSIVE** | Registros en A que NO están en B (antijoin) |
| **Sintaxis recomendada** | `FROM A INNER JOIN B ON A.id = B.id` |
| **JOIN sin INNER** | Funciona en PostgreSQL, pero usar `INNER` por estándar |

---

> **Tip Final del DBA Senior:**
>
> El 99% de mis consultas usan solo tres tipos de JOIN:
>
> 1. **`INNER JOIN`** → Cuando sé que la relación existe y quiero datos combinados
> 2. **`LEFT JOIN`** → Cuando quiero preservar la tabla principal aunque no haya relación
> 3. **`LEFT JOIN ... WHERE ... IS NULL`** → Cuando quiero encontrar "huérfanos" o "excepciones"
>
> **Nunca uso `RIGHT JOIN`** porque es más fácil leer `LEFT JOIN` invirtiendo el orden de las tablas.
>
> **Ejemplo de LEFT EXCLUSIVE JOIN (muy útil):**
> ```sql
> -- Países sin idiomas registrados (posible error de datos)
> SELECT c.Name FROM country c
> LEFT JOIN countrylanguage l ON c.Code = l.CountryCode
> WHERE l.Language IS NULL;
> 
> -- Clientes sin órdenes en el último año
> SELECT c.* FROM customers c
> LEFT JOIN orders o ON c.id = o.customer_id AND o.order_date > '2024-01-01'
> WHERE o.id IS NULL;
> ```
>
> **Próxima clase:** Ejercicios prácticos con `INNER JOIN`, `LEFT JOIN` y `LEFT EXCLUSIVE JOIN` usando nuestras tablas `country`, `city`, `continent` y `countrylanguage`.