# Terminología SQL: DDL, DML, TCL, DQL y Estructura de Consultas

**Objetivos:**

- Conocer la terminología estándar de SQL (DDL, DML, TCL, DQL)
- Comprender qué tipo de comandos pertenece a cada categoría
- Reforzar la estructura completa de una consulta `SELECT`
- Recordar los operadores y cláusulas ya aprendidas
- Prepararse para la introducción de `HAVING` y temas avanzados

---

## Terminología SQL: Categorías de Comandos

### DDL — Data Definition Language (Lenguaje de Definición de Datos)

| Comando | Propósito | Ejemplo |
|---------|-----------|---------|
| `CREATE` | Crear tablas, bases de datos, índices | `CREATE TABLE users (...)` |
| `ALTER` | Modificar estructura existente | `ALTER TABLE users ADD COLUMN email` |
| `DROP` | Eliminar tablas u objetos | `DROP TABLE users` |
| `TRUNCATE` | Vaciar tabla (eliminar todos los datos) | `TRUNCATE TABLE users` |

> *"DDL se refiere a la definición, creación y alteración de tablas."*

### DML — Data Manipulation Language (Lenguaje de Manipulación de Datos)

| Comando | Propósito | Ejemplo |
|---------|-----------|---------|
| `INSERT` | Agregar registros | `INSERT INTO users (name) VALUES ('Ana')` |
| `UPDATE` | Modificar registros existentes | `UPDATE users SET name = 'Ana' WHERE id = 1` |
| `DELETE` | Eliminar registros | `DELETE FROM users WHERE id = 1` |

> *"DML hace referencia a inserciones, eliminaciones y actualizaciones."*

### TCL — Transaction Control Language (Lenguaje de Control de Transacciones)

| Comando | Propósito | Ejemplo |
|---------|-----------|---------|
| `COMMIT` | Confirmar cambios permanentemente | `COMMIT;` |
| `ROLLBACK` | Revertir cambios no confirmados | `ROLLBACK;` |
| `BEGIN` | Iniciar una transacción | `BEGIN;` |

> *"COMMIT es decirle a la base de datos 'estoy seguro de lo que acabo de hacer, impacta'. ROLLBACK revierte todo lo que acabo de hacer."*

### DQL — Data Query Language (Lenguaje de Consulta de Datos)

| Comando | Propósito | Ejemplo |
|---------|-----------|---------|
| `SELECT` | Consultar datos | `SELECT * FROM users` |

> *"DQL son básicamente los SELECT y todo lo que hemos estado viendo."*

---

## Resumen de Categorías

| Categoría | Nombre | Comandos | Acción |
|-----------|--------|----------|--------|
| **DDL** | Data Definition Language | `CREATE`, `ALTER`, `DROP`, `TRUNCATE` | Definir estructura |
| **DML** | Data Manipulation Language | `INSERT`, `UPDATE`, `DELETE` | Manipular datos |
| **TCL** | Transaction Control Language | `COMMIT`, `ROLLBACK`, `BEGIN` | Controlar transacciones |
| **DQL** | Data Query Language | `SELECT` | Consultar datos |

> *"No pretendo que ustedes se lo memoricen, solo sepan que existe. Cuando lo necesiten pueden regresar a ver la presentación."*

---

## Refuerzo: Cláusulas y Operadores Vistos

### Funciones Agregadas (Aggregate Functions)

| Función | Propósito |
|---------|-----------|
| `COUNT()` | Contar filas |
| `SUM()` | Sumar valores |
| `AVG()` | Promedio |
| `MAX()` | Valor máximo |
| `MIN()` | Valor mínimo |

### Cláusulas de Agrupación y Ordenamiento

| Cláusula | Propósito |
|----------|-----------|
| `GROUP BY` | Agrupar filas para funciones agregadas |
| `HAVING` | Filtrar después de agrupar (próxima clase) |
| `ORDER BY` | Ordenar resultados (ASC/DESC) |
| `LIMIT` | Limitar cantidad de resultados |
| `OFFSET` | Saltar registros (paginación) |

### Operadores de Filtrado (WHERE)

| Operador | Propósito | Ejemplo |
|----------|-----------|---------|
| `=` | Igualdad | `followers = 4` |
| `>` / `<` | Mayor / Menor | `followers > 1000` |
| `>=` / `<=` | Mayor o igual / Menor o igual | `followers >= 4600` |
| `<>` | Diferente | `followers <> 0` |
| `AND` | Ambas condiciones deben cumplirse | `a = 1 AND b = 2` |
| `OR` | Al menos una condición debe cumplirse | `a = 1 OR b = 2` |
| `BETWEEN` | Dentro de un rango (inclusive) | `followers BETWEEN 100 AND 200` |
| `LIKE` | Búsqueda con comodines | `name LIKE 'J%'` |
| `IN` | Dentro de una lista de valores | `city IN ('Santiago', 'Valpo')` |
| `IS NULL` | Valor es nulo | `email IS NULL` |
| `IS NOT NULL` | Valor no es nulo | `email IS NOT NULL` |

### Prioridad de operadores

| Prioridad | Operadores |
|-----------|------------|
| Más alta | Paréntesis `()` |
| | `AND` |
| Más baja | `OR` |

> *"Podemos trabajar con paréntesis para asegurarnos de que las condiciones se ejecuten de la manera que nosotros queremos."*

---

## Estructura General de una Consulta SELECT

### Orden de escritura (sintaxis)

```sql
SELECT [DISTINCT] columnas_o_funciones
FROM tabla
WHERE condiciones_filtro
GROUP BY columnas_agrupadas
HAVING condiciones_post_agrupacion
ORDER BY columnas [ASC|DESC]
LIMIT cantidad
OFFSET salto;
```

### Orden de ejecución lógica (importante)

```
1. FROM      → ¿De qué tabla?
2. WHERE     → ¿Qué filas filtro?
3. GROUP BY  → ¿Cómo agrupo?
4. HAVING    → ¿Qué grupos filtro?
5. SELECT    → ¿Qué columnas muestro?
6. ORDER BY  → ¿Cómo ordeno?
7. LIMIT/    → ¿Cuántas filas devuelvo?
   OFFSET
```

> *"No es necesario que pongan todos. Van a ir definiendo cada uno según la necesidad."*

---

## Ejemplo Completo con Múltiples Cláusulas

```sql
SELECT 
    followers,
    COUNT(*) AS cantidad,
    ROUND(AVG(following), 2) AS avg_following
FROM users
WHERE followers BETWEEN 1000 AND 2000
GROUP BY followers
HAVING COUNT(*) > 1
ORDER BY followers DESC
LIMIT 10;
```

| Cláusula | Propósito en este ejemplo |
|----------|--------------------------|
| `SELECT` | Muestra followers, cantidad y promedio de following |
| `FROM` | Tabla users |
| `WHERE` | Solo followers entre 1000 y 2000 |
| `GROUP BY` | Agrupa por cada valor de followers |
| `HAVING` | Solo grupos con más de 1 usuario |
| `ORDER BY` | Ordena de mayor a menor followers |
| `LIMIT` | Solo 10 resultados |

---

## Frases Clave del Instructor

> *"Cuando estaba trabajando en una institución, eventualmente me tocó irme a hablar con un DBA y me dijo 'ejecuta un DML para hacer la cosa' y yo ¿qué se está refiriendo?"*

> *"No pretendo que ustedes se lo memoricen, solo sepan que existe. Cuando lo necesiten pueden regresar a ver la presentación."*

> *"El mismo WHERE que usamos para seleccionar registros, lo podemos usar en UPDATE y DELETE."*

> *"Podemos trabajar con paréntesis para asegurarnos de que las condiciones se ejecuten de la manera que nosotros queremos."*

> *"Esta es la estructura básica que tenemos que tener mentalizada: SELECT, FROM, WHERE, GROUP BY, HAVING, ORDER BY, LIMIT, OFFSET."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **DDL** | CREATE, ALTER, DROP, TRUNCATE (definición de estructura) |
| **DML** | INSERT, UPDATE, DELETE (manipulación de datos) |
| **TCL** | COMMIT, ROLLBACK (control de transacciones) |
| **DQL** | SELECT (consultas) |
| **Orden de escritura** | SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY → LIMIT → OFFSET |
| **Orden de ejecución** | FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT/OFFSET |
| **Próxima clase** | HAVING (filtrado post-agrupación) |

---

> **Tip Final del DBA Senior:**
>
> La terminología DDL/DML/DCL/TCL (algunos añaden DCL para permisos) es el idioma que hablamos los DBAs. Cuando alguien te dice "ejecuta un DML", espera que sepas que quiere decir `INSERT`/`UPDATE`/`DELETE`.
>
> **En el día a día:**
> - Los desarrolladores juniors dicen "hacer un query"
> - Los seniors dicen "ejecutar un DML" o "correr un SELECT"
> - Los DBAs dicen "un DDL con ALTER TABLE" o "un DML con UPDATE masivo"
>
> **Sobre el orden de ejecución:** Es fundamental entenderlo. Por ejemplo, no puedes usar un alias del `SELECT` en el `WHERE` porque el `WHERE` se ejecuta antes. Pero sí puedes usarlo en `ORDER BY` porque se ejecuta después.
>
> ```sql
> -- Esto NO funciona (WHERE no conoce el alias)
> SELECT id * 10 AS decena FROM users WHERE decena > 50;
> 
> -- Esto SÍ funciona (ORDER BY sí conoce el alias)
> SELECT id * 10 AS decena FROM users ORDER BY decena;
> ```
>
> **Próxima clase:** `HAVING` — el filtro que se aplica después de `GROUP BY`, perfecto para responder preguntas como "¿qué valores de followers aparecen más de 5 veces?"