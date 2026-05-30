# DISTINCT — Eliminando Duplicados en Resultados

**Objetivos:**

- Comprender el propósito de `SELECT DISTINCT`
- Aplicar `DISTINCT` para obtener valores únicos de una columna
- Identificar las limitaciones de `DISTINCT` con datos sucios
- Comparar `DISTINCT` con `GROUP BY` para obtener valores únicos
- Reconocer cuándo es más apropiado usar una tabla de referencia normalizada

---

## El Problema: Obtener Valores Únicos

### Situación

Alguien nos pide: "Quiero la lista de todos los países donde tenemos al menos un usuario."

### Solución con GROUP BY (vista anterior)

```sql
SELECT country, COUNT(*) AS total
FROM users
GROUP BY country
ORDER BY country;
```

**Resultado:** Muestra cada país y cuántos usuarios tiene.

| country | total |
|---------|-------|
| Anguila | 4 |
| Monaco | 9 |
| Singapore | 9 |
| Venezuela | 4 |

### Solución con DISTINCT (solo países, sin conteo)

```sql
SELECT DISTINCT country
FROM users
ORDER BY country;
```

**Resultado:**

| country |
|---------|
| Anguila |
| Monaco |
| Singapore |
| Venezuela |

> *"Si solo quiero el listado de los países únicos, puedo hacer `SELECT DISTINCT country`."*

---

## Sintaxis de DISTINCT

### Forma básica

```sql
SELECT DISTINCT columna1, columna2, ...
FROM tabla
WHERE condiciones;
```

### Ejemplos

```sql
-- Países únicos
SELECT DISTINCT country FROM users;

-- Combinaciones únicas de país y ciudad
SELECT DISTINCT country, city FROM users;

-- Nombres únicos (si hay homónimos, se ven una vez)
SELECT DISTINCT first_name FROM users;
```

---

## DISTINCT vs GROUP BY

| Aspecto | `DISTINCT` | `GROUP BY` |
|---------|-----------|------------|
| **Propósito principal** | Eliminar duplicados en resultados | Agrupar para funciones agregadas |
| **Puede usar agregaciones** | ❌ No | ✅ Sí (`COUNT`, `SUM`, `AVG`) |
| **Rendimiento en columnas únicas** | Similar | Similar |
| **Legibilidad para lista simple** | ✅ Más clara | ❌ Menos clara |
| **Ejemplo típico** | `SELECT DISTINCT country` | `SELECT country, COUNT(*)` |

### ¿Cuándo usar cada uno?

| Necesidad | Usar |
|-----------|------|
| "Lista de países con usuarios" | `DISTINCT` |
| "Cuántos usuarios por país" | `GROUP BY` |
| "Países con más de 5 usuarios" | `GROUP BY` + `HAVING` |

---

## Limitaciones y Problemas con DISTINCT

### El problema de los datos sucios

Supongamos que la columna `country` tiene estos valores:

| country |
|---------|
| 'Venezuela' |
| 'Venezuela ' (con espacio al final) |
| 'Venezuela' |
| 'venezuela' (minúsculas) |

**Resultado de DISTINCT:**

| country |
|---------|
| Venezuela |
| Venezuela (con espacio) |
| venezuela |

> *"Si ustedes tuvieran 'Venezuela' sin espacio y 'Venezuela ' con espacio, eso les daría dos resultados diferentes."*

### Soluciones para limpiar datos

```sql
-- Limpiar espacios con TRIM
SELECT DISTINCT TRIM(country) FROM users;

-- Uniformar mayúsculas/minúsculas
SELECT DISTINCT UPPER(TRIM(country)) FROM users;

-- Combinar ambas
SELECT DISTINCT UPPER(TRIM(country)) AS country_normalized FROM users;
```

---

## La Mejor Práctica: Normalización

### Problema de almacenar países como texto

| Problema | Consecuencia |
|----------|--------------|
| Espacios extras | 'Venezuela' ≠ 'Venezuela ' |
| Mayúsculas/minúsculas | 'Venezuela' ≠ 'venezuela' |
| Variantes del nombre | 'EE.UU' vs 'Estados Unidos' |
| Inconsistencia tipográfica | 'México' vs 'Mexico' (sin acento) |

### Solución: Tabla de países separada

```sql
-- Tabla de países (normalizada)
CREATE TABLE countries (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

-- Tabla de usuarios con referencia a países
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    country_id INTEGER REFERENCES countries(id)
);
```

### Beneficios

| Beneficio | Explicación |
|-----------|-------------|
| **Consistencia** | El país se ingresa una sola vez en la tabla `countries` |
| **Sin errores tipográficos** | Se selecciona desde un menú, no se escribe libre |
| **Ahorro de espacio** | Se almacena un ID entero (4 bytes) vs texto variable |
| **Rapidez** | Índices sobre enteros son más rápidos |

> *"Lo mejor que podríamos hacer es no almacenar el país como texto, sino almacenar un ID que referencie a una tabla de países."*

---

## DISTINCT con Múltiples Columnas

### Sintaxis

```sql
SELECT DISTINCT column1, column2 FROM tabla;
```

### Ejemplo

```sql
-- Combinaciones únicas de país y first_name
SELECT DISTINCT country, first_name
FROM users
ORDER BY country, first_name;
```

**Resultado:** Cada combinación aparece una sola vez.

| country | first_name |
|---------|------------|
| Anguila | Ana |
| Anguila | Carlos |
| Monaco | Ana |
| Monaco | Luis |

Si hay dos "Ana" en Anguila, solo aparece una vez en el resultado.

---

## DISTINCT con Funciones Agregadas

### Contar valores únicos

```sql
-- ¿Cuántos países diferentes tienen usuarios?
SELECT COUNT(DISTINCT country) AS paises_distintos
FROM users;
```

**Resultado (ejemplo):** 47

### Comparación

```sql
SELECT 
    COUNT(country) AS total_registros,
    COUNT(DISTINCT country) AS paises_distintos
FROM users;
```

| total_registros | paises_distintos |
|----------------|------------------|
| 1032 | 47 |

---

## Ejemplos Prácticos

### Ejemplo 1: Nombres únicos de usuarios

```sql
-- ¿Cuántos nombres diferentes hay?
SELECT DISTINCT first_name FROM users ORDER BY first_name;
```

### Ejemplo 2: Combinaciones únicas de followers y following

```sql
-- Pares únicos (followers, following)
SELECT DISTINCT followers, following 
FROM users 
ORDER BY followers;
```

### Ejemplo 3: Países con usuarios (versión limpia)

```sql
-- Limpiando espacios y mayúsculas
SELECT DISTINCT UPPER(TRIM(country)) AS country_clean
FROM users
ORDER BY country_clean;
```

---

## Frases Clave del Instructor

> *"Si solo quiero el listado de los países únicos, puedo hacer `SELECT DISTINCT country`."*

> *"Si ustedes tuvieran 'Venezuela' con espacio y 'Venezuela' sin espacio, eso les daría dos resultados diferentes."*

> *"Lo mejor que podríamos hacer es no almacenar el país como texto, sino almacenar un ID que referencie a una tabla de países."*

> *"No hay mucho más que hablar de DISTINCT. Es simple pero útil."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Propósito de DISTINCT** | Eliminar filas duplicadas en resultados |
| **Sintaxis** | `SELECT DISTINCT columna FROM tabla` |
| **Múltiples columnas** | `SELECT DISTINCT col1, col2 FROM tabla` |
| **Contar únicos** | `COUNT(DISTINCT columna)` |
| **Problema común** | Datos sucios (espacios, mayúsculas) |
| **Solución** | `TRIM()`, `UPPER()` o normalizar con tabla de referencia |
| **Mejor práctica** | Usar IDs en lugar de texto repetido |

---

> **Tip Final del DBA Senior:**
>
> `DISTINCT` es como una navaja suiza: simple y útil para muchas tareas cotidianas.
>
> **Casos de uso frecuentes:**
> ```sql
> -- 1. ¿Qué categorías tenemos en la tienda?
> SELECT DISTINCT category FROM products;
> 
> -- 2. ¿Qué años tienen ventas?
> SELECT DISTINCT EXTRACT(YEAR FROM sale_date) FROM sales;
> 
> -- 3. ¿Qué clientes han comprado (sin duplicados)?
> SELECT DISTINCT customer_id FROM orders;
> ```
>
> **Advertencia importante:** `DISTINCT` examina **todas** las filas para eliminar duplicados. En tablas muy grandes (millones de filas), esto puede ser costoso. Asegúrate de tener índices en las columnas que usas con `DISTINCT` si el rendimiento es un problema.
>
> **Dato curioso:** En PostgreSQL, `SELECT DISTINCT` es equivalente a `SELECT ... GROUP BY` con todas las columnas del `SELECT`. Internamente, PostgreSQL puede usar el mismo plan de ejecución para ambos.
>
> **Próxima clase:** Operador `IN` — filtrar por múltiples valores sin escribir múltiples condiciones `OR`.