# Introducción a JOINs y UNIONs — Uniendo Resultados de Múltiples Tablas

**Objetivos:**

- Diferenciar entre `JOIN` (unir tablas horizontalmente) y `UNION` (apilar resultados verticalmente)
- Identificar los tipos de `JOIN` más comunes: `INNER`, `LEFT`, `RIGHT`, `FULL OUTER`
- Comprender casos de uso prácticos (ej. clientes que nunca han hecho órdenes)
- Reconocer el peligro del "comma join" implícito (producto cartesiano)
- Prepararse para ejercicios prácticos con múltiples tablas

---

## JOIN vs UNION: Diferencia Fundamental

### ¿Qué hacen?

| Operación | Acción | Analogía |
|-----------|--------|----------|
| **`JOIN`** | Combina columnas de diferentes tablas **horizontalmente** | Pegar hojas de Excel lado a lado |
| **`UNION`** | Apila filas de diferentes consultas **verticalmente** | Pegar hojas de Excel una debajo de otra |

### Representación visual

```
JOIN (horizontal)               UNION (vertical)

Tabla A         Tabla B         Consulta 1        Consulta 2
┌────┐          ┌────┐           ┌────┐            ┌────┐
│ a1 │          │ b1 │           │ r1 │            │ s1 │
│ a2 │          │ b2 │           │ r2 │            │ s2 │
│ a3 │          │ b3 │           │ r3 │            │ s3 │
└────┘          └────┘           └────┘            └────┘
    ╲            ╱                    ╲            ╱
     ╲          ╱                       ╲          ╱
      ╲        ╱                         ╲        ╱
     ┌────────────┐                    ┌────────────┐
     │ a1 │ b1 │  │                    │ r1 │       │
     │ a2 │ b2 │  │                    │ r2 │       │
     │ a3 │ b3 │  │                    │ r3 │       │
     └────────────┘                    │ s1 │       │
        (más columnas)                 │ s2 │       │
                                       │ s3 │       │
                                       └────────────┘
                                      (más filas)
```

---

## UNION: Apilando Resultados

### Definición del instructor

> *"Cuando hablamos de uniones (UNION), es cuando tienes un query que regresa, por ejemplo, 3 columnas y le puedes hacer un UNION y va a unir el siguiente resultado."*

### Sintaxis básica

```sql
SELECT col1, col2 FROM tabla1
UNION
SELECT col1, col2 FROM tabla2;
```

### Requisitos para UNION

| Requisito | Explicación |
|-----------|-------------|
| **Mismo número de columnas** | Ambas consultas deben tener la misma cantidad de columnas |
| **Tipos compatibles** | Las columnas correspondientes deben ser de tipos de datos compatibles |
| **Mismo orden** | El orden de las columnas determina cómo se apilan |

### Variantes de UNION

| Variante | Comportamiento |
|----------|----------------|
| `UNION` | Elimina duplicados (más lento, pero resultados únicos) |
| `UNION ALL` | Mantiene duplicados (más rápido) |

### Ejemplo conceptual

```sql
-- Países de América Central
SELECT Name FROM country WHERE Continent = 'Central America'
UNION
-- Países del resto de América
SELECT Name FROM country WHERE Continent = 'North America' OR Continent = 'South America'
UNION
-- Países de otros continentes
SELECT Name FROM country WHERE Continent NOT LIKE '%America%';
```

> *"Puedes atacar un problema una cosa a la vez. Resuelves América Central, luego los demás continentes, y los unes."*

---

## JOIN: Combinando Tablas Horizontalmente

### Definición

Los `JOIN` permiten combinar filas de dos o más tablas basándose en una condición de relación (generalmente una Foreign Key).

### Tipos de JOIN

| Tipo | Qué devuelve | Representación |
|------|--------------|----------------|
| **`INNER JOIN`** | Solo filas que coinciden en ambas tablas | (A ∩ B) |
| **`LEFT JOIN`** | Todas las filas de la izquierda + coincidencias de la derecha | A completo |
| **`RIGHT JOIN`** | Todas las filas de la derecha + coincidencias de la izquierda | B completo |
| **`FULL OUTER JOIN`** | Todas las filas de ambas tablas | (A ∪ B) |
| **`CROSS JOIN`** | Producto cartesiano (todas las combinaciones) | A × B |

---

## Diagramas de Venn para JOINs

### Basados en el PDF del instructor

```
INNER JOIN                      LEFT JOIN
┌─────────┐                     ┌─────────┐
│    ┌────┼────┐                │ ████████┼────┐
│    │████│    │                │ ████████│    │
│    └────┼────┘                │ ████████│    │
└─────────┘                     └─────────┴────┘
A ∩ B (coincidencias)           Todo A + coincidencias de B

RIGHT JOIN                      FULL OUTER JOIN
┌─────────┐                     ┌─────────┐
│    ┌────┼────┐                │ ████████┼██████│
│    │    │████│                │ ████████┼██████│
│    └────┼────┘                │ ████████┼██████│
└─────────┘                     └─────────┴─────┘
Todo B + coincidencias de A     Todo A y todo B
```

---

## Casos de Uso Prácticos

### Ejemplo 1: Clientes que nunca han hecho órdenes (LEFT JOIN + IS NULL)

```sql
-- Pregunta: ¿Qué clientes nunca han comprado?
SELECT c.*
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;
```

### Ejemplo 2: Países con sus ciudades (INNER JOIN)

```sql
-- Pregunta: ¿Qué ciudades pertenecen a qué país?
SELECT c.Name AS country, ct.Name AS city
FROM country c
INNER JOIN city ct ON c.Code = ct.CountryCode;
```

### Ejemplo 3: Todos los países, tengan o no ciudades (LEFT JOIN)

```sql
-- Pregunta: Lista de países, mostrando ciudades si existen
SELECT c.Name AS country, ct.Name AS city
FROM country c
LEFT JOIN city ct ON c.Code = ct.CountryCode;
```

---

## Advertencia: El Comma Join (Producto Cartesiano)

### ¿Qué es?

```sql
-- ⚠️ PELIGROSO si olvidas la condición
SELECT * FROM country, city;
```

### ¿Qué hace?

| Sin condición `WHERE` | Consecuencia |
|----------------------|--------------|
| Producto cartesiano | Cada fila de `country` se combina con **todas** las filas de `city` |
| 239 países × 4,000 ciudades | ~1,000,000 filas de resultado (generalmente no deseado) |

### Comparación

```sql
-- ❌ Mal: producto cartesiano implícito
SELECT * FROM country, city 
WHERE country.Continent = 'Asia';  -- FALTA la relación país-ciudad

-- ✅ Bien: INNER JOIN explícito
SELECT * FROM country
INNER JOIN city ON country.Code = city.CountryCode
WHERE country.Continent = 'Asia';
```

> *"El comma join (WHERE implícito) lleva a posibles errores. Muchos años yo prefería usar ese, pero lleva a caer muy fácilmente en errores."*

### Recomendación

| Época | Estilo | Riesgo |
|-------|--------|--------|
| Antiguo (SQL-86) | `FROM tabla1, tabla2 WHERE tabla1.id = tabla2.id` | Alto (olvidar condición) |
| Moderno (SQL-92) | `FROM tabla1 JOIN tabla2 ON tabla1.id = tabla2.id` | Bajo (condición explícita) |

**Siempre usar `JOIN ... ON` explícito.**

---

## Tipos de JOIN en Detalle

### INNER JOIN (el más común)

```sql
SELECT * FROM country
INNER JOIN city ON country.Code = city.CountryCode;
```

**Resultado:** Solo países que tienen al menos una ciudad.

### LEFT JOIN (izquierda = todos)

```sql
SELECT * FROM country
LEFT JOIN city ON country.Code = city.CountryCode;
```

**Resultado:** Todos los países, con datos de ciudad si existen (NULL si no).

### RIGHT JOIN (derecha = todos)

```sql
SELECT * FROM country
RIGHT JOIN city ON country.Code = city.CountryCode;
```

**Resultado:** Todas las ciudades, con datos de país si existen.

### FULL OUTER JOIN (ambos lados)

```sql
SELECT * FROM country
FULL OUTER JOIN city ON country.Code = city.CountryCode;
```

**Resultado:** Todos los países Y todas las ciudades.

---

## Nuestro Dataset para Practicar JOINs

| Tabla | Propósito | Relación |
|-------|-----------|----------|
| `country` | Países | Principal |
| `city` | Ciudades | `city.CountryCode` → `country.Code` |
| `countrylanguage` | Idiomas | `countrylanguage.CountryCode` → `country.Code` |
| `continent` | Continentes | `country.Continent` → `continent.code` |

### Ejemplo de JOIN con nuestras tablas

```sql
-- Países con su continente (ya normalizado)
SELECT 
    c.Name AS country,
    cnt.name AS continent
FROM country c
INNER JOIN continent cnt ON c.Continent = cnt.code;
```

---

## Lo Que Veremos en Esta Sección

| Tema | Descripción |
|------|-------------|
| `INNER JOIN` | Unir tablas solo donde hay coincidencia |
| `LEFT JOIN` | Mantener todas las filas de la tabla izquierda |
| `RIGHT JOIN` | Mantener todas las filas de la tabla derecha |
| `FULL OUTER JOIN` | Mantener todas las filas de ambas tablas |
| `UNION` y `UNION ALL` | Apilar resultados verticalmente |
| Casos prácticos | Clientes sin órdenes, países sin ciudades, etc. |

---

## Frases Clave del Instructor

> *"JOIN y UNION son cosas diferentes. JOIN combina columnas, UNION apila filas."*

> *"Puedes atacar un problema una cosa a la vez: resuelves una parte, luego la otra, y las unes con UNION."*

> *"El comma join lleva a posibles errores. Muchos años yo prefería usar ese, pero lleva a caer muy fácilmente en errores."*

> *"Hay varias tareas, muchos ejercicios. No se preocupen porque vamos a aprender a hacer joins y uniones en esta sección."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **UNION** | Apila resultados verticalmente (mismo número de columnas) |
| **JOIN** | Combina tablas horizontalmente (relaciona filas) |
| **INNER JOIN** | Solo coincidencias (A ∩ B) |
| **LEFT JOIN** | Todas las filas izquierda + coincidencias derecha |
| **RIGHT JOIN** | Todas las filas derecha + coincidencias izquierda |
| **FULL OUTER JOIN** | Todas las filas de ambas (A ∪ B) |
| **Comma JOIN (peligro)** | Producto cartesiano si se omite condición |
| **Recomendación** | Siempre usar `JOIN ... ON` explícito |

---

> **Tip Final del DBA Senior:**
>
> La diferencia entre `JOIN` y `UNION` es un clásico en entrevistas. Recuerda:
> - `JOIN` → **horizontal** → más columnas
> - `UNION` → **vertical** → más filas
>
> **Sobre el comma join:** El instructor tiene razón. Yo también usé el estilo antiguo (`FROM a, b WHERE a.id = b.id`) por años. Pero desde que adopté `JOIN ... ON`, mis errores por condiciones olvidadas se redujeron drásticamente.
>
> **Ejemplo de un error que cometí (y no olvido):**
> ```sql
> -- ❌ Olvidé la condición WHERE
> SELECT * FROM orders, customers;
> -- Resultado: 10,000 órdenes × 1,000 clientes = 10,000,000 filas
> -- La base de datos se colapsó por 5 minutos
> ```
>
> **Siempre usar JOIN explícito:**
> ```sql
> -- ✅ Explícito, condición siempre visible
> SELECT * FROM orders 
> INNER JOIN customers ON orders.customer_id = customers.id;
> ```
>
> **Próxima clase:** Comenzaremos con ejercicios prácticos de `INNER JOIN` usando nuestras tablas `country`, `city`, y `continent`. Veremos cómo unir datos y qué pasa cuando no hay coincidencias.
