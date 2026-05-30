# Función GROUP BY — Agrupando Datos para Estadísticas por Categoría

**Objetivos:**

- Comprender la diferencia entre `AND` y `OR` en condiciones `WHERE`
- Identificar el error de usar `AND` con valores mutuamente excluyentes
- Aprender a contar registros agrupados con `GROUP BY`
- Interpretar mensajes de error sobre columnas fuera de `GROUP BY`
- Ordenar resultados agrupados con `ORDER BY`

---

## El Problema: Encontrar Usuarios con Valores Extremos

### Situación

Sabemos por la clase anterior que:

| Función | Resultado |
|---------|-----------|
| `MIN(followers)` | 4 |
| `MAX(followers)` | 4999 |

Pero no sabemos:
- ¿Cuántos usuarios tienen 4 followers?
- ¿Cuántos usuarios tienen 4999 followers?
- ¿Quiénes son esos usuarios?

### Consulta inicial para ver los datos

```sql
SELECT first_name, last_name, followers
FROM users;
```

---

## Condiciones con AND vs OR

### El error común: usar AND con valores excluyentes

```sql
-- ❌ INCORRECTO: Esto nunca devolverá resultados
SELECT first_name, last_name, followers
FROM users
WHERE followers = 4 AND followers = 4999;
```

**¿Por qué falla?**

| Condición | ¿Puede ser verdad? |
|-----------|-------------------|
| `followers = 4` | Sí, para algunos registros |
| `followers = 4999` | Sí, para otros registros |
| `4 AND 4999` | **NO** — ningún registro puede tener ambos valores simultáneamente |

> *"Es como que yo diga que 4 es igual a 4999, lo cual siempre va a ser false."*

### La solución: usar OR

```sql
-- ✅ CORRECTO: Registros con 4 O con 4999 followers
SELECT first_name, last_name, followers
FROM users
WHERE followers = 4 OR followers = 4999;
```

**Resultado:** 12 filas (5 con 4999, 7 con 4)

| followers | cantidad |
|-----------|----------|
| 4 | 7 usuarios |
| 4999 | 5 usuarios |

---

## Tabla de Verdad: AND vs OR

| Condición A | Condición B | ¿A AND B? | ¿A OR B? |
|-------------|-------------|-----------|----------|
| Verdadero | Verdadero | Verdadero | Verdadero |
| Verdadero | Falso | Falso | Verdadero |
| Falso | Verdadero | Falso | Verdadero |
| Falso | Falso | Falso | Falso |

### Analogía útil

| Operador | Significado en español |
|----------|----------------------|
| `AND` | "y también" (ambas condiciones) |
| `OR` | "o bien" (cualquiera de las dos) |

```
AND: "Quiero personas que tengan 4 años Y tengan 99 años" → Nadie cumple
OR:  "Quiero personas que tengan 4 años O tengan 99 años" → Abuelos y bebés
```

---

## Contando con GROUP BY

### El problema de mezclar agregaciones con columnas

```sql
-- ❌ Esto NO funciona
SELECT COUNT(*), followers
FROM users
WHERE followers = 4 OR followers = 4999;
```

**Mensaje de error:**

```
ERROR: column "users.followers" must appear in the GROUP BY clause 
or be used in an aggregate function
```

> *"El error es muy importante. Me dice que la columna followers tiene que aparecer en GROUP BY o ser usada en una función de agregación."*

### La solución: GROUP BY

```sql
SELECT followers, COUNT(*) AS cantidad
FROM users
WHERE followers = 4 OR followers = 4999
GROUP BY followers;
```

**Resultado:**

| followers | cantidad |
|-----------|----------|
| 4 | 7 |
| 4999 | 5 |

---

## Estructura de un Query con GROUP BY

### Orden correcto de las cláusulas

```sql
SELECT columnas_agrupadas, FUNCION_AGREGACION(columna)
FROM tabla
WHERE condiciones_filtro
GROUP BY columnas_agrupadas
ORDER BY columnas_agrupadas [ASC|DESC];
```

### Ejemplo completo

```sql
SELECT 
    followers, 
    COUNT(*) AS cantidad
FROM users
WHERE followers = 4 OR followers = 4999
GROUP BY followers
ORDER BY followers DESC;
```

**Resultado (ORDER BY DESC):**

| followers | cantidad |
|-----------|----------|
| 4999 | 5 |
| 4 | 7 |

---

## Regla Fundamental de GROUP BY

> **Toda columna en el `SELECT` que no sea una función agregada DEBE estar en `GROUP BY`.**

| ✅ Correcto | ❌ Incorrecto |
|-------------|---------------|
| `SELECT followers, COUNT(*)` | `SELECT followers, COUNT(*)` |
| `GROUP BY followers` | (falta GROUP BY) |

### Ejemplos válidos

```sql
-- Una columna agrupada
SELECT followers, COUNT(*) FROM users GROUP BY followers;

-- Múltiples columnas agrupadas
SELECT first_name, last_name, COUNT(*) 
FROM users 
GROUP BY first_name, last_name;

-- Funciones agregadas múltiples
SELECT 
    followers, 
    COUNT(*) AS cantidad,
    MIN(id) AS primer_usuario,
    MAX(id) AS ultimo_usuario
FROM users 
GROUP BY followers;
```

---

## Aplicación Práctica: Rangos de Seguidores

### Ejemplo: ¿Cuántos usuarios hay en cada rango de followers?

```sql
-- Contar usuarios por cada valor exacto de followers
SELECT 
    followers, 
    COUNT(*) AS cantidad
FROM users
WHERE followers BETWEEN 4500 AND 4999
GROUP BY followers
ORDER BY followers;
```

**Resultado:**

| followers | cantidad |
|-----------|----------|
| 4501 | 1 |
| 4523 | 1 |
| ... | ... |
| 4999 | 5 |

---

## Orden de Ejecución de un Query SQL

Es importante entender el **orden lógico** en que SQL ejecuta las cláusulas:

```
1. FROM   → ¿De qué tabla?
2. WHERE  → ¿Qué filas filtro?
3. GROUP BY → ¿Cómo agrupo?
4. SELECT → ¿Qué columnas muestro?
5. ORDER BY → ¿Cómo ordeno?
```

Esto explica por qué el alias en `SELECT` no se puede usar en `WHERE` (el `WHERE` se ejecuta antes).

---

## Frases Clave del Instructor

> *"El `AND` significa que ambas condiciones tienen que cumplirse. Los followers no pueden ser 4 y a la vez 4999."*

> *"Los errores son muy importantes. Léanlos, porque dicen exactamente qué está mal."*

> *"El error me dice que la columna followers tiene que aparecer en GROUP BY o ser usada en una función de agregación."*

> *"Esto es súper genial y puede ayudarles muchísimo."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **`AND` vs `OR`** | `AND` (ambas condiciones), `OR` (cualquiera) |
| **Error común** | Usar `AND` con valores mutuamente excluyentes |
| **GROUP BY** | Agrupa filas con valores iguales |
| **Regla GROUP BY** | Toda columna no-agregada en SELECT debe estar en GROUP BY |
| **Mensaje de error** | "column must appear in GROUP BY clause" |
| **Orden de cláusulas** | `WHERE` → `GROUP BY` → `ORDER BY` |
| **Aplicación** | Contar cuántos usuarios tiene cada valor de followers |

---

> **Tip Final del DBA Senior:**
>
> El error de `GROUP BY` es uno de los más comunes entre quienes empiezan con SQL. La regla es simple: **todo lo que no sea COUNT, SUM, AVG, MIN o MAX va en GROUP BY**.
>
> **Ejercicio para practicar:**
> ```sql
> -- ¿Cuántos usuarios tienen cada cantidad de followers?
> SELECT followers, COUNT(*) 
> FROM users 
> GROUP BY followers 
> ORDER BY followers;
> 
> -- ¿Cuál es el promedio de following por cada valor de followers?
> SELECT followers, AVG(following) 
> FROM users 
> GROUP BY followers;
> ```
>
> **Próxima clase:** `HAVING` — el `WHERE` para grupos. Permite filtrar resultados después de agrupar, como "mostrar solo los valores de followers que aparecen más de 10 veces".
