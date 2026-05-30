# Funciones Agregadas — COUNT, MIN, MAX, AVG, SUM y ROUND

**Objetivos:**

- Utilizar `COUNT(*)` para contar el total de registros en una tabla
- Emplear `MIN()` y `MAX()` para encontrar valores extremos
- Calcular promedios con `AVG()`
- Sumar columnas numéricas con `SUM()`
- Redondear resultados decimales con `ROUND()`
- Comprender la diferencia entre funciones agregadas y selección de filas individuales

---

## ¿Por qué Funciones Agregadas?

### El problema

Una tabla puede tener miles de millones de registros. Contarlos uno por uno o exportarlos a Excel para hacer cálculos **no es eficiente**.

> *"Contarlos uno por uno, exportarlos a Excel y sacar los cálculos es algo que no debería de hacerse en una base de datos. ¿No sería interesante que ustedes pudieran sacar toda esa información desde la misma base de datos?"*

### La solución

Las funciones agregadas realizan cálculos sobre conjuntos de filas y devuelven **un solo valor**.

| Función | Propósito | Resultado |
|---------|-----------|-----------|
| `COUNT(*)` | Cuenta filas | Un número |
| `MIN(columna)` | Valor mínimo | Un valor |
| `MAX(columna)` | Valor máximo | Un valor |
| `AVG(columna)` | Promedio | Un decimal |
| `SUM(columna)` | Suma total | Un número |

---

## COUNT(): Contar Registros

### Sintaxis básica

```sql
SELECT COUNT(*) FROM users;
```

### Resultado del dataset

| count |
|-------|
| 1032 |

### Con alias (recomendado)

```sql
SELECT COUNT(*) AS total_usuarios FROM users;
```

| total_usuarios |
|----------------|
| 1032 |

### COUNT vs límite del cliente visual

| Cliente visual | Límite por defecto | ¿Muestra el total real? |
|----------------|-------------------|------------------------|
| Table Plus | 100 filas | ❌ No (solo 100) |
| pgAdmin | ~100-500 | ❌ No |
| `COUNT(*)` | Sin límite | ✅ Sí (siempre el total real) |

> **Advertencia del instructor:** "Tengan presente que es más confiable hacer el `COUNT(*)` de la tabla, porque Table Plus puede mostrar solo 100 filas y decir '100 filas, auto-limit 100'."

---

## MIN() y MAX(): Valores Extremos

### Mínimo de seguidores

```sql
SELECT MIN(followers) AS min_followers FROM users;
```

**Resultado:**

| min_followers |
|---------------|
| 4 |

> *"El valor mínimo de seguidores es 4. Puede haber una o más personas con 4 seguidores."*

### Máximo de seguidores

```sql
SELECT MAX(followers) AS max_followers FROM users;
```

**Resultado:**

| max_followers |
|---------------|
| 4999 |

> *"Puede haber una o más personas que tienen 4,999 seguidores."*

### Importante: MIN/MAX NO devuelven la fila completa

```sql
-- ❌ Esto NO funciona como esperas
SELECT first_name, MIN(followers) FROM users;
-- Error: column "first_name" must appear in GROUP BY

-- ✅ Esto solo da el valor mínimo, no quién lo tiene
SELECT MIN(followers) FROM users;
```

Para saber **quién** tiene el mínimo/máximo, necesitas subconsultas o `ORDER BY` con `LIMIT` (se verá más adelante).

---

## AVG(): Promedio

### Sintaxis

```sql
SELECT AVG(followers) AS avg_followers FROM users;
```

**Resultado:**

| avg_followers |
|---------------|
| 2572.6... (muchos decimales) |

### Promedio manual (para entender la función)

```sql
SELECT 
    SUM(followers) / COUNT(*) AS avg_manual
FROM users;
```

> **Nota:** `AVG()` automáticamente ignora valores `NULL`. La división manual no. En este dataset no hay NULLs, pero es una diferencia importante.

---

## SUM(): Sumar Columna

### Sintaxis

```sql
SELECT SUM(followers) AS total_followers FROM users;
```

**Resultado:**

| total_followers |
|-----------------|
| (suma de todos los followers de los 1,032 usuarios) |

### Caso de uso: Combinar con AVG

```sql
SELECT 
    COUNT(*) AS total_usuarios,
    SUM(followers) AS suma_followers,
    AVG(followers) AS promedio_followers
FROM users;
```

---

## ROUND(): Redondear Decimales

### El problema de AVG

`AVG()` a menudo devuelve muchos decimales:

```sql
SELECT AVG(followers) FROM users;
-- Resultado: 2572.634... (muchos decimales)
```

### Solución con ROUND

```sql
SELECT ROUND(AVG(followers)) AS avg_redondeado FROM users;
```

**Resultado:**

| avg_redondeado |
|----------------|
| 2573 |

### ROUND con precisión

```sql
-- Redondear a 2 decimales
SELECT ROUND(AVG(followers), 2) AS avg_2_decimales FROM users;

-- Redondear a 0 decimales (entero)
SELECT ROUND(AVG(followers), 0) AS avg_entero FROM users;
```

### Comportamiento del redondeo

| Valor original | `ROUND(valor, 0)` |
|----------------|-------------------|
| 2572.4 | 2572 |
| 2572.5 | 2573 |
| 2572.6 | 2573 |

> *"El average es 2572 punto 6 y obviamente aquí redondeado lo está incrementando en 1. Lo está redondeando correctamente."*

---

## Consultas de Ejemplo Combinadas

### Estadísticas completas de followers

```sql
SELECT 
    COUNT(*) AS total_usuarios,
    MIN(followers) AS min_followers,
    MAX(followers) AS max_followers,
    ROUND(AVG(followers), 2) AS avg_followers,
    SUM(followers) AS suma_followers
FROM users;
```

**Resultado esperado:**

| total_usuarios | min_followers | max_followers | avg_followers | suma_followers |
|----------------|---------------|---------------|---------------|----------------|
| 1032 | 4 | 4999 | 2572.63 | ~2,655,000 |

### Comparativa entre followers y following

```sql
SELECT 
    ROUND(AVG(followers), 2) AS avg_followers,
    ROUND(AVG(following), 2) AS avg_following,
    ROUND(AVG(following) - AVG(followers), 2) AS diferencia
FROM users;
```

---

## Diferencia Clave: Funciones Agregadas vs Selección de Filas

| ¿Qué quieres saber? | Función | ¿Devuelve? |
|--------------------|---------|------------|
| Cuántos usuarios hay | `COUNT(*)` | Un número |
| El mínimo de seguidores | `MIN(followers)` | Un número |
| El máximo de seguidores | `MAX(followers)` | Un número |
| El promedio de seguidores | `AVG(followers)` | Un número |
| **Quién** tiene el mínimo | Subconsulta o `ORDER BY` + `LIMIT` | Fila(s) completa(s) |

> **Importante:** Las funciones agregadas **resumen** datos. No devuelven filas individuales. Para saber *qué fila* tiene el valor mínimo o máximo, necesitas otro tipo de consulta (subconsultas o `ORDER BY` con `LIMIT`).

---

## Hoja de Atajos: Funciones Agregadas en PostgreSQL

| Función | Propósito | Ejemplo |
|---------|-----------|---------|
| `COUNT(*)` | Contar filas | `COUNT(*) AS total` |
| `COUNT(DISTINCT col)` | Contar valores únicos | `COUNT(DISTINCT first_name)` |
| `MIN(col)` | Valor mínimo | `MIN(followers)` |
| `MAX(col)` | Valor máximo | `MAX(followers)` |
| `AVG(col)` | Promedio | `AVG(followers)` |
| `SUM(col)` | Suma | `SUM(followers)` |
| `ROUND(col, n)` | Redondear a n decimales | `ROUND(AVG(followers), 2)` |

---

## Frases Clave del Instructor

> *"Contarlos uno por uno, exportarlos a Excel y sacar los cálculos es algo que no debería de hacerse en una base de datos."*

> *"Es más confiable hacer el `COUNT(*)` de la tabla que confiar en el límite del cliente visual."*

> *"Los alias ayudan muchísimo, especialmente cuando creas vistas."*

> *"Todo lo que las personas van a pedir, en su cabeza poco a poco lo van a ir traduciendo a comandos de SQL."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **COUNT(*)** | Número total de filas (1,032 en el dataset) |
| **MIN(followers)** | Valor mínimo (4) |
| **MAX(followers)** | Valor máximo (4999) |
| **AVG(followers)** | Promedio (~2572.63) |
| **ROUND()** | Redondear decimales |
| **Importante** | Agregadas NO devuelven qué fila tiene el extremo |
| **Documentación** | Enlace a funciones agregadas de PostgreSQL |
| **Próxima clase** | GROUP BY para estadísticas por categoría |

---

> **Tip Final del DBA Senior:**
> 
> Las funciones agregadas son el **pan de cada día** en el mundo de los datos. En mis 10+ años:
> - Los ejecutivos quieren `COUNT(*)` y `SUM()`
> - Los analistas quieren `AVG()` y `ROUND()`
> - Los auditores quieren `MIN()` y `MAX()`
> 
> **Dato curioso:** PostgreSQL tiene más de 50 funciones agregadas además de las básicas: `stddev()` (desviación estándar), `variance()`, `mode()` (moda), `median()` (mediana, con extensiones), `percentile_cont()` (percentiles).
> 
> **Ejercicio para practicar:**
> ```sql
> -- ¿Cuál es la diferencia promedio entre followers y following?
> SELECT AVG(followers - following) AS diferencia_promedio FROM users;
> 
> -- ¿Cuántos usuarios tienen más seguidores que seguidos?
> SELECT COUNT(*) FROM users WHERE followers > following;
> ```
> 
> **Próxima clase:** `GROUP BY` — aquí es donde las funciones agregadas se vuelven realmente poderosas, porque podremos responder preguntas como "¿cuál es el promedio de seguidores por cada letra del alfabeto?" o "¿cuántos usuarios hay por cada rango de seguidores?".