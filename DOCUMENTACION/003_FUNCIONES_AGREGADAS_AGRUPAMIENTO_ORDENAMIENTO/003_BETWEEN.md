# Filtros con WHERE, Operadores de Comparación y BETWEEN

**Objetivos:**

- Filtrar registros con condiciones simples usando `WHERE`
- Combinar múltiples condiciones con `AND`
- Ordenar resultados con `ORDER BY` (ASC / DESC)
- Utilizar el operador `BETWEEN` para rangos numéricos
- Comprender la diferencia entre `BETWEEN` y operadores de comparación (`>=` y `<=`)

---

## Condiciones Simples con WHERE

### Sintaxis básica

```sql
SELECT columnas
FROM tabla
WHERE condición;
```

### Ejemplo: followers mayores a 4600

```sql
SELECT first_name, last_name, followers
FROM users
WHERE followers > 4600;
```

**Resultado:** 85 registros (en el dataset de ejemplo)

| first_name | last_name | followers |
|------------|-----------|-----------|
| ... | ... | > 4600 |

> **Tip del instructor:** "Hay un buen grupo de personas que los siguen más de 4600 personas."

---

## Múltiples Condiciones con AND

### ¿Qué hace AND?

Combina dos o más condiciones. **Todas** deben cumplirse para que el registro sea incluido.

```sql
SELECT columnas
FROM tabla
WHERE condicion1 AND condicion2;
```

### Ejemplo: followers entre 4600 y 4700 (excluyendo límites)

```sql
SELECT first_name, last_name, followers
FROM users
WHERE followers > 4600 AND followers < 4700;
```

| followers incluidos | followers excluidos |
|--------------------|--------------------|
| 4601, 4602, ..., 4699 | 4600, 4700 |

### Tabla de verdad del AND

| Condición 1 | Condición 2 | Resultado AND |
|-------------|-------------|---------------|
| Verdadero | Verdadero | ✅ Incluido |
| Verdadero | Falso | ❌ Excluido |
| Falso | Verdadero | ❌ Excluido |
| Falso | Falso | ❌ Excluido |

---

## Incluyendo Límites: Mayor o Igual (>=) / Menor o Igual (<=)

### ¿Cómo incluir los valores en los bordes?

```sql
-- Incluye 4600 y 4700
SELECT first_name, last_name, followers
FROM users
WHERE followers >= 4600 AND followers <= 4700;
```

| Operador | Significado | ¿Incluye el valor? |
|----------|-------------|-------------------|
| `>` | Mayor que | ❌ No |
| `>=` | Mayor o igual que | ✅ Sí |
| `<` | Menor que | ❌ No |
| `<=` | Menor o igual que | ✅ Sí |

### Visualización

```
Valores:  4600  4601  4602  ...  4699  4700  4701
          ────────────────────────────────────────
> 4600:         └────────────────────┘            (excluye 4600)
>= 4600: └─────────────────────────┘             (incluye 4600)
< 4700:  └────────────────────┘                   (excluye 4700)
<= 4700: └──────────────────────────┘            (incluye 4700)
```

> **Nota del instructor:** "Si ustedes quieren incluir esos datos, tiene que poner menor o igual o mayor o igual."

---

## ORDER BY: Ordenando Resultados

### Sintaxis

```sql
SELECT columnas
FROM tabla
WHERE condición
ORDER BY columna [ASC | DESC];
```

### Orden ascendente (menor a mayor)

```sql
SELECT first_name, last_name, followers
FROM users
WHERE followers BETWEEN 4600 AND 4700
ORDER BY followers ASC;
```

| followers (ASC) |
|-----------------|
| 4600 |
| 4601 |
| 4602 |
| ... |
| 4700 |

### Orden descendente (mayor a menor)

```sql
SELECT first_name, last_name, followers
FROM users
WHERE followers BETWEEN 4600 AND 4700
ORDER BY followers DESC;
```

| followers (DESC) |
|------------------|
| 4700 |
| 4699 |
| 4698 |
| ... |
| 4600 |

### Orden por múltiples columnas

```sql
-- Ordenar primero por followers (descendente), luego por first_name (ascendente)
ORDER BY followers DESC, first_name ASC;
```

> **Tip del instructor:** "Order by followers asc, los que vimos como casi casi que el español: followers ascending."

---

## BETWEEN: La Forma más Legible para Rangos

### Sintaxis

```sql
WHERE columna BETWEEN valor_inferior AND valor_superior
```

### Equivalencia

```sql
-- Estas dos consultas son equivalentes:
WHERE followers BETWEEN 4600 AND 4700

WHERE followers >= 4600 AND followers <= 4700
```

### Ventajas de BETWEEN

| Ventaja | Explicación |
|---------|-------------|
| **Legibilidad** | Más fácil de leer y entender |
| **Menos código** | Una línea en lugar de dos condiciones |
| **Menos errores** | Menos probabilidad de escribir `>=` cuando querías `>` |

### Ejemplo práctico

```sql
SELECT first_name, last_name, followers
FROM users
WHERE followers BETWEEN 4600 AND 4700
ORDER BY followers DESC;
```

**Resultado:** Todos los usuarios con followers entre 4600 y 4700 (inclusive).

---

## BETWEEN con Límites Excluyentes

### El problema

`BETWEEN` es **inclusivo** por defecto (incluye los límites).

### La solución para excluir límites

```sql
-- Para excluir el límite inferior (4600)
WHERE followers BETWEEN 4601 AND 4700

-- Para excluir el límite superior (4700)
WHERE followers BETWEEN 4600 AND 4699

-- Para excluir ambos límites
WHERE followers BETWEEN 4601 AND 4699
```

> **Nota del instructor:** "Si ustedes quisieran excluir el 4600, tendrían que poner 4601. Lo mismo si quisieran excluir el 4700, poner 4699."

---

## Resumen de Operadores de Comparación

| Operador | Significado | Ejemplo |
|----------|-------------|---------|
| `=` | Igual a | `followers = 5000` |
| `<>` o `!=` | Diferente de | `followers <> 5000` |
| `>` | Mayor que | `followers > 5000` |
| `>=` | Mayor o igual que | `followers >= 5000` |
| `<` | Menor que | `followers < 5000` |
| `<=` | Menor o igual que | `followers <= 5000` |
| `BETWEEN` | Entre (inclusive) | `followers BETWEEN 4600 AND 4700` |

---

## Ejemplos Combinados

### Ejemplo 1: Usuarios con muchos seguidores

```sql
SELECT first_name, last_name, followers, following
FROM users
WHERE followers > 10000
ORDER BY followers DESC;
```

### Ejemplo 2: Usuarios con más seguidores que seguidos

```sql
SELECT first_name, last_name, followers, following
FROM users
WHERE followers > following
ORDER BY (followers - following) DESC;
```

### Ejemplo 3: Rango específico con BETWEEN

```sql
SELECT first_name, last_name, followers
FROM users
WHERE followers BETWEEN 4600 AND 4700
ORDER BY followers DESC;
```

---

## Buenas Prácticas

| Práctica | ¿Por qué? |
|----------|-----------|
| **Usa BETWEEN para rangos** | Más legible, menos propenso a errores |
| **Siempre usa ORDER BY con LIMIT** | Resultados predecibles |
| **Verifica con SELECT antes de UPDATE/DELETE** | Asegura que la condición es correcta |
| **Documenta rangos excluyentes** | `BETWEEN 4601 AND 4699` (excluye bordes) |

---

## Frases Clave del Instructor

> *"Si ustedes quieren incluir esos datos, tiene que poner menor o igual o mayor o igual."*

> *"Order by followers asc, los que vimos como casi casi que el español: followers ascending."*

> *"BETWEEN es exactamente lo mismo y es un poco más fácil de leer."*

> *"Tengan presente ese pequeño detalle" (sobre inclusión/exclusión de límites).*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Filtro básico** | `WHERE columna > valor` |
| **Múltiples condiciones** | `AND` (todas deben cumplirse) |
| **Incluir límites** | `>=` y `<=` |
| **Ordenar resultados** | `ORDER BY columna ASC` (ascendente) / `DESC` (descendente) |
| **Rangos legibles** | `BETWEEN valor1 AND valor2` (inclusivo) |
| **Excluir límites con BETWEEN** | Ajustar valores (ej. 4601 en lugar de 4600) |
| **Dataset** | 1,032 usuarios con followers ranging |

---

> **Tip Final del DBA Senior:**
> 
> El `BETWEEN` es uno de esos operadores que parecen triviales pero que en 10 años sigo usando a diario. Es especialmente útil en consultas de reportes:
> 
> ```sql
> -- Reporte mensual: ventas de enero
> WHERE fecha BETWEEN '2024-01-01' AND '2024-01-31'
> 
> -- Rangos de edad para segmentación
> WHERE edad BETWEEN 18 AND 35
> 
> -- Rangos de precios para catálogo
> WHERE precio BETWEEN 10000 AND 50000
> ```
> 
> **Sobre los límites:** El detalle de inclusión/exclusión que menciona el instructor es CRÍTICO. En producción, un `BETWEEN` mal entendido puede incluir o excluir datos que no deberías. Siempre verifico con un `SELECT COUNT(*)` antes de confiar en un reporte.
> 
> **Próxima clase:** Veremos `DISTINCT` para eliminar duplicados y empezaremos con funciones agregadas como `COUNT`, `SUM`, y `AVG`. Con el dataset de 1,032 usuarios, esto se pondrá muy interesante.