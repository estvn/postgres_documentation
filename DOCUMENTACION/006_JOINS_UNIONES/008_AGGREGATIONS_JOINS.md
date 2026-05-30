# Funciones Agregadas con JOINs y Unión de Resultados (UNION)

**Objetivos:**

- Aplicar funciones agregadas (`COUNT`, `GROUP BY`) sobre resultados de JOINs
- Diferenciar entre `INNER JOIN` y `FULL OUTER JOIN` en consultas agregadas
- Manejar valores nulos o cero en resultados agregados usando `UNION`
- Asignar alias a columnas agregadas para ordenamiento (`ORDER BY`)
- Descomponer problemas complejos en consultas más simples y unirlas

---

## El Problema: Contar Países por Continente con Nombre Legible

### Situación inicial

La tabla `country` tiene `continent_id` (código numérico), no el nombre.

```sql
-- ❌ Resultado poco legible: códigos, no nombres
SELECT Continent, COUNT(*) AS total
FROM country
GROUP BY Continent
ORDER BY Continent;
```

**Resultado:**

| Continent | total |
|-----------|-------|
| 1 | 58 |
| 3 | 50 |
| 4 | 45 |
| ... | ... |

> *"Yo no sé si el 58 es de Asia, África u Oceanía. No es humanamente fácil de comprender."*

---

## Solución con INNER JOIN

### Objetivo de la tarea

> *"Hagan un INNER JOIN con la tabla continent para mostrar el nombre del continente. Ordénenlo por COUNT(*) de forma ascendente (primero los continentes con menos países)."*

### Consulta esperada

```sql
SELECT 
    B.name AS continent_name,
    COUNT(*) AS total_paises
FROM country A
INNER JOIN continent B ON A.Continent = B.code
GROUP BY B.name
ORDER BY COUNT(*) ASC;
```

**Resultado:**

| continent_name | total_paises |
|----------------|--------------|
| Antarctica | 0 |
| Oceania | 14 |
| South America | 14 |
| ... | ... |
| Africa | 58 |

---

## El Problema de INNER JOIN: Excluye Continentes sin Países

### ¿Qué pasa con FULL OUTER JOIN?

```sql
SELECT 
    B.name AS continent_name,
    COUNT(*) AS total_paises
FROM country A
FULL OUTER JOIN continent B ON A.Continent = B.code
GROUP BY B.name
ORDER BY total_paises ASC;
```

**Resultado:**

| continent_name | total_paises |
|----------------|--------------|
| Central Asia | 1 |
| North Asia | 1 |
| South Asia | 1 |
| Antarctica | 0 |
| Africa | 58 |
| ... | ... |

### ¿Por qué aparece 1 en lugar de 0?

> *"Si lo hago con FULL OUTER JOIN, estoy contando las apariciones que tenemos de North Asia, Central Asia y South Asia en la tabla continent. Hay un registro por cada continente."*

**Explicación:** `COUNT(*)` cuenta filas. Para `North Asia`, hay **1 fila** en el resultado del JOIN (aunque `country_name` sea NULL). Por eso da 1, no 0.

---

## Solución: Descomponer el Problema con UNION

### Estrategia del instructor

> *"Cuando tengan que escribir queries complejos y no estén seguros, resuelvan el problema en partes pequeñas y luego únanlas."*

### Parte 1: Continentes CON países (usando INNER JOIN)

```sql
SELECT 
    B.name AS continent_name,
    COUNT(*) AS total_paises
FROM country A
INNER JOIN continent B ON A.Continent = B.code
GROUP BY B.name
```

**Resultado:** Africa 58, Asia 50, Europe 45, etc.

### Parte 2: Continentes SIN países (usando LEFT EXCLUSIVE JOIN)

```sql
SELECT 
    B.name AS continent_name,
    0 AS total_paises
FROM continent B
LEFT JOIN country A ON A.Continent = B.code
WHERE A.Code IS NULL
```

**Resultado:**

| continent_name | total_paises |
|----------------|--------------|
| Central Asia | 0 |
| North Asia | 0 |
| South Asia | 0 |

> *"Central Asia, North Asia y South Asia tienen 0 países. Eso es el resultado que yo estaba esperando."*

### Unir ambas partes con UNION

```sql
-- Continentes CON países
SELECT 
    B.name AS continent_name,
    COUNT(*) AS total_paises
FROM country A
INNER JOIN continent B ON A.Continent = B.code
GROUP BY B.name

UNION

-- Continentes SIN países
SELECT 
    B.name AS continent_name,
    0 AS total_paises
FROM continent B
LEFT JOIN country A ON A.Continent = B.code
WHERE A.Code IS NULL

ORDER BY total_paises ASC, continent_name ASC;
```

**Resultado final:**

| continent_name | total_paises |
|----------------|--------------|
| Central Asia | 0 |
| North Asia | 0 |
| South Asia | 0 |
| Antarctica | 0 |
| Oceania | 14 |
| South America | 14 |
| ... | ... |
| Africa | 58 |

---

## Manejo del ORDER BY en UNION

### El problema

```sql
-- ❌ Esto no funciona: COUNT(*) no existe como columna en el SELECT externo
ORDER BY COUNT(*);
```

### Solución 1: Usar alias

```sql
SELECT B.name, COUNT(*) AS total FROM ... 
UNION 
SELECT B.name, 0 AS total FROM ...
ORDER BY total ASC;
```

### Solución 2: Ordenar por nombre (funciona porque `name` existe en ambas)

```sql
ORDER BY continent_name ASC;
```

> *"¿Por qué name lo logra determinar? Porque name es una columna que existe en ambas consultas."*

### Solución 3: Ordenar por posición de columna (no recomendado)

```sql
ORDER BY 2 ASC;  -- 2 = segunda columna (total_paises)
```

---

## Aplicando Beautify a UNION Queries

### El trade-off

| Formato | Ventaja | Desventaja |
|---------|---------|------------|
| **Sin beautify** | UNION es visualmente evidente | Menor legibilidad general |
| **Con beautify** | Código más limpio | UNION puede perderse entre líneas |

> *"Si le pasan el beautify, esto se hace un poquito más difícil de leer. Se lo pueden dejar de las dos maneras."*

---

## Resumen de la Estrategia: Divide y Vencerás

### Pasos recomendados

| Paso | Acción | Resultado |
|------|--------|-----------|
| 1 | Resolver continentes CON países | INNER JOIN + GROUP BY |
| 2 | Resolver continentes SIN países | LEFT EXCLUSIVE JOIN + 0 |
| 3 | Unir con `UNION` | Un solo resultado |
| 4 | Ordenar con alias | Resultado final ordenado |

> *"Cuando tengan que escribir queries complejos o uniones complejas y técnicamente no estén seguros, resuelvan el problema en formas pequeñas."*

---

## Frases Clave del Instructor

> *"Cuando hacen uniones entre tablas, pueden hacer funciones de agrupación, agregación o funciones personalizadas como si la unión fuera una única tabla."*

> *"Yo no sé si el 58 es de Asia, África u Oceanía. No es humanamente fácil de comprender."*

> *"Si lo hago con FULL OUTER JOIN, estoy contando las apariciones de North Asia en la tabla continent."*

> *"Cuando tengan que escribir queries complejos, resuelvan el problema en formas pequeñas."*

> *"Central Asia, North Asia y South Asia tienen 0 países. Eso es el resultado que yo estaba esperando."*

> *"¿Por qué name lo logra determinar? Porque name es una columna que existe en ambas consultas."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Problema** | Mostrar continentes con conteo de países (incluyendo 0) |
| **INNER JOIN** | Solo muestra continentes con países |
| **FULL OUTER JOIN** | Muestra continentes sin países pero COUNT da 1 (no 0) |
| **Solución** | UNION de dos consultas: países + continentes sin países |
| **Primera consulta** | INNER JOIN con COUNT(*) |
| **Segunda consulta** | LEFT EXCLUSIVE JOIN con 0 |
| **ORDER BY** | Usar alias (total_paises) o nombre de columna común |

---

> **Tip Final del DBA Senior:**
>
> La estrategia de "divide y vencerás" que muestra el instructor es exactamente cómo abordo problemas complejos en producción.
>
> **Mi flujo de trabajo:**
>
> ```sql
> -- 1. Escribo las partes por separado, verifico resultados
> -- Parte A: continentes con países
> SELECT b.name, COUNT(*) FROM country a JOIN continent b ON a.continent = b.code GROUP BY b.name;
> 
> -- Parte B: continentes sin países
> SELECT b.name, 0 FROM continent b LEFT JOIN country a ON b.code = a.continent WHERE a.code IS NULL;
> 
> -- 2. Verifico que las columnas coincidan (mismo número, mismos tipos)
> -- 3. Uno con UNION ALL (más rápido, no necesito eliminar duplicados)
> -- 4. Agrego ORDER BY al final
> ```
>
> **Dato importante:** Usé `UNION ALL` en lugar de `UNION`. Las dos consultas no tienen registros duplicados entre sí (una tiene países, la otra no), así que `UNION ALL` es más rápido.
>
> **Versión final optimizada:**
> ```sql
> SELECT b.name AS continent, COUNT(a.code) AS total_countries
> FROM continent b
> LEFT JOIN country a ON a.continent = b.code
> GROUP BY b.name
> ORDER BY total_countries ASC, b.name ASC;
> ```
>
> **¿Por qué funciona?** `COUNT(a.code)` cuenta solo valores no NULL. Para continentes sin países, `a.code` es NULL → cuenta 0. ¡No necesito UNION!
>
> **Lección:** Siempre hay múltiples formas de resolver un problema en SQL. La solución del instructor con UNION es válida y educativa. La solución con `LEFT JOIN + COUNT(columna)` es más compacta. Ambas son correctas.
>
> **Próxima clase:** Seguimos con ejercicios prácticos de JOINs y funciones agregadas.