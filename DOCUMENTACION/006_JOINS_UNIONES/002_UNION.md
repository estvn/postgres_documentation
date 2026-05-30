# UNION y UNION ALL — Uniendo Resultados de Múltiples Consultas

**Objetivos:**

- Comprender la diferencia entre `UNION` y `UNION ALL`
- Aprender a unir resultados de múltiples consultas en un solo resultado
- Identificar el requisito de compatibilidad de tipos de datos en `UNION`
- Aplicar `ORDER BY` al resultado final de una unión
- Reconocer casos de uso prácticos para `UNION` (reportes, consolidación)

---

## ¿Qué es UNION?

> *"UNION es básicamente una forma de unir resultados. Es sumamente útil cuando tienen varios resultados que quieren unir en un solo Resulset."*

### Concepto fundamental

`UNION` permite combinar los resultados de **dos o más consultas** en un solo conjunto de resultados.

```
Consulta 1: 3 filas          Consulta 2: 2 filas
┌─────────┐                  ┌─────────┐
│ Asia    │                  │ Europa  │
│ Africa  │                  │ América │
│ Europa  │                  └─────────┘
└─────────┘                        │
      │                             │
      └──────────┬──────────────────┘
                 ▼
            UNION (5 filas)
         ┌─────────┐
         │ Asia    │
         │ Africa  │
         │ Europa  │
         │ América │
         └─────────┘
```

---

## Ejemplo Práctico con Continentes

### Tabla `continent`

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

### Consulta 1: Continentes de América

```sql
SELECT * FROM continent WHERE name LIKE '%America%';
```

**Resultado:**

| code | name |
|------|------|
| 5 | North America |
| 7 | South America |
| 8 | Central America |

### Consulta 2: Asia y Europa

```sql
SELECT * FROM continent WHERE code IN (3, 4);
```

**Resultado:**

| code | name |
|------|------|
| 3 | Asia |
| 4 | Europe |

### Uniendo los resultados con UNION

```sql
-- América (primer query)
SELECT * FROM continent WHERE name LIKE '%America%'
UNION
-- Asia y Europa (segundo query)
SELECT * FROM continent WHERE code IN (3, 4);
```

**Resultado final:**

| code | name |
|------|------|
| 3 | Asia |
| 4 | Europe |
| 5 | North America |
| 7 | South America |
| 8 | Central America |

> *"Tengo el resultado de América y tengo el resultado de Asia y Europa, pero si me piden unirlos, es fácil: quito el punto y coma y pongo UNION."*

---

## UNION vs UNION ALL

### Diferencia clave

| Comando | Comportamiento | Duplicados |
|---------|----------------|------------|
| `UNION` | Elimina duplicados | ❌ No |
| `UNION ALL` | Mantiene duplicados | ✅ Sí |

### Ejemplo con duplicados

```sql
-- Primer query: devuelve 'Asia'
SELECT name FROM continent WHERE code = 3

UNION

-- Segundo query: también devuelve 'Asia'
SELECT name FROM continent WHERE code = 3
```

**Resultado con UNION:** 1 fila (Asia)
**Resultado con UNION ALL:** 2 filas (Asia, Asia)

### Rendimiento

| Comando | Velocidad | Uso típico |
|---------|-----------|------------|
| `UNION` | Más lento (requiere ordenar y eliminar duplicados) | Cuando necesitas resultados únicos |
| `UNION ALL` | Más rápido (solo concatena) | Cuando sabes que no hay duplicados o no importan |

---

## Requisitos Críticos para UNION

### Regla 1: Mismo número de columnas

```sql
-- ❌ No funciona: diferente número de columnas
SELECT code, name FROM continent WHERE code = 3
UNION
SELECT name FROM continent WHERE code = 4;

-- ✅ Correcto: mismo número de columnas
SELECT code, name FROM continent WHERE code = 3
UNION
SELECT code, name FROM continent WHERE code = 4;
```

### Regla 2: Tipos de datos compatibles

```sql
-- ❌ No funciona: texto no se puede unir con número
SELECT name FROM continent WHERE code = 3   -- devuelve texto
UNION
SELECT code FROM continent WHERE code = 4;  -- devuelve número

-- ✅ Correcto: mismos tipos
SELECT name FROM continent WHERE code = 3
UNION
SELECT name FROM continent WHERE code = 4;
```

> *"Si intentas poner un número (3) y un texto ('Europa'), no se puede porque los tipos no hacen match. Las columnas tienen que tener el mismo tipo de datos."*

### Ejemplo de error por tipos incompatibles

```sql
-- Intento fallido
SELECT 1 AS id, 'texto' AS valor
UNION
SELECT 2, 3;  -- ❌ 'texto' (texto) vs 3 (número)
```

**Mensaje de error:**
```
ERROR: UNION types text and integer cannot be matched
```

---

## ORDER BY en UNION

### ¿Dónde va el ORDER BY?

El `ORDER BY` se aplica **al resultado final de la unión**, no a las consultas individuales.

```sql
SELECT * FROM continent WHERE name LIKE '%America%'
UNION
SELECT * FROM continent WHERE code IN (3, 4)
ORDER BY name ASC;
```

**Resultado ordenado:**

| code | name |
|------|------|
| 3 | Asia |
| 8 | Central America |
| 4 | Europe |
| 5 | North America |
| 7 | South America |

> *"Primero se unen los resultados, luego se aplica el ORDER BY."**

---

## Casos de Uso Prácticos para UNION

### 1. Reportes que combinan datos de diferentes fuentes

```sql
-- Ventas del primer trimestre (Q1)
SELECT 'Q1' AS trimestre, SUM(monto) AS total FROM ventas WHERE fecha BETWEEN '2024-01-01' AND '2024-03-31'
UNION ALL
-- Ventas del segundo trimestre (Q2)
SELECT 'Q2' AS trimestre, SUM(monto) AS total FROM ventas WHERE fecha BETWEEN '2024-04-01' AND '2024-06-30';
```

### 2. Unir resultados de diferentes tablas

```sql
-- Unir todos los nombres de países y ciudades en una sola lista
SELECT name AS nombre, 'País' AS tipo FROM country
UNION
SELECT name AS nombre, 'Ciudad' AS tipo FROM city
ORDER BY nombre;
```

### 3. Consolidar datos históricos

```sql
SELECT * FROM pedidos_2023
UNION ALL
SELECT * FROM pedidos_2024;
```

---

## Consideraciones sobre Índices y Rendimiento

> *"La ventaja de las uniones es que también usan los índices de las tablas subyacentes."*

| Aspecto | Explicación |
|---------|-------------|
| **Índices** | Cada SELECT individual puede usar sus propios índices |
| **UNION vs UNION ALL** | `UNION ALL` es más rápido (no elimina duplicados) |
| **Complejidad** | Múltiples consultas pueden ser más costosas que una sola bien optimizada |

---

## Advertencia: Orden de Ejecución

```sql
-- Esto NO es válido (ORDER BY en consulta individual)
(SELECT * FROM continent WHERE code = 3 ORDER BY name)
UNION
(SELECT * FROM continent WHERE code = 4 ORDER BY name);

-- ✅ Válido (ORDER BY al final)
SELECT * FROM continent WHERE code = 3
UNION
SELECT * FROM continent WHERE code = 4
ORDER BY name;
```

---

## Frases Clave del Instructor

> *"UNION es básicamente una forma de unir resultados. Es sumamente útil cuando tienen varios resultados que quieren unir en un solo Resulset."*

> *"Si intentas poner un número y un texto, no se puede porque los tipos no hacen match. Las columnas tienen que tener el mismo tipo de datos."*

> *"La ventaja de las uniones es que también usan los índices. Principalmente yo he usado UNION para generar reportes."*

> *"TODO esto lo pudimos haber hecho con un solo IN, pero obviamente quiero explicar la parte de las uniones."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **UNION** | Concatena resultados y elimina duplicados |
| **UNION ALL** | Concatena resultados sin eliminar duplicados (más rápido) |
| **Requisito 1** | Mismo número de columnas en todas las consultas |
| **Requisito 2** | Tipos de datos compatibles entre columnas correspondientes |
| **ORDER BY** | Se aplica al resultado final, no a las consultas individuales |
| **Caso de uso principal** | Reportes que combinan múltiples fuentes |
| **Próxima clase** | INNER JOIN y tipos de JOINs |

---

> **Tip Final del DBA Senior:**
>
> `UNION` es una herramienta que uso con frecuencia para generar reportes que combinan datos de diferentes tablas o períodos.
>
> **Mi recomendación:** Siempre usa `UNION ALL` a menos que estés seguro de que necesitas eliminar duplicados. Es más rápido y no desperdicia recursos ordenando y comparando filas.
>
> **Ejemplo típico en producción:**
> ```sql
> -- Combinar logs de diferentes entornos
> (SELECT 'PROD' AS ambiente, * FROM logs_prod WHERE fecha >= '2024-01-01')
> UNION ALL
> (SELECT 'STG' AS ambiente, * FROM logs_stg WHERE fecha >= '2024-01-01')
> ORDER BY fecha DESC LIMIT 1000;
> ```
>
> **Nota sobre `UNION` vs `JOIN`:** No confundir. `UNION` apila filas verticalmente. `JOIN` combina columnas horizontalmente. Son complementarios, no sustitutos.
>
> **Próxima clase:** Veremos `INNER JOIN` — la forma más común de relacionar tablas en consultas complejas.