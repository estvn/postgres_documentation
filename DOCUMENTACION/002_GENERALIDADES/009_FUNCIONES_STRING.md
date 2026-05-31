# Funciones de Strings en SELECT (LOWER, UPPER, LENGTH, CONCAT, TRIM)

**Objetivos:**

- Aprender a seleccionar columnas específicas en lugar de usar `*`
- Utilizar funciones de strings: `LOWER()`, `UPPER()`, `LENGTH()`, `CONCAT()`
- Implementar alias (`AS`) para renombrar columnas en resultados
- Concatenar textos usando `CONCAT()` y el operador `||`
- Generar valores constantes y realizar operaciones matemáticas en `SELECT`
- Comprender que estas transformaciones NO modifican los datos originales

---

## Selección de Columnas Específicas

### En lugar de `*` (todas las columnas)

```sql
-- Seleccionar todas las columnas (menos control)
SELECT * FROM users;

-- Seleccionar columnas específicas (más control)
SELECT id, name FROM users;
```

| Ventaja de seleccionar columnas específicas |
|---------------------------------------------|
| Mejor rendimiento (menos datos transferidos) |
| Más legible (sabes exactamente qué obtienes) |
| Evita problemas con columnas grandes (BLOBs, TEXT largos) |

### Regla del trailing comma

```sql
-- ✅ Correcto
SELECT id, name FROM users;

-- ❌ Incorrecto (coma después de la última columna)
SELECT id, name, FROM users;
```

> **Importante:** Después de la última columna en el `SELECT`, **no va coma**.

---

## Transformación de Texto: LOWER() y UPPER()

### ¿Qué hacen?

| Función | Efecto | Ejemplo |
|---------|--------|---------|
| `LOWER(texto)` | Convierte a **minúsculas** | `'Fernando'` → `'fernando'` |
| `UPPER(texto)` | Convierte a **mayúsculas** | `'Fernando'` → `FERNANDO` |

### Aplicación en SELECT

```sql
-- Mostrar nombres en minúsculas (sin modificar la tabla)
SELECT name, LOWER(name) FROM users;
```

**Resultado:**

| name | lower |
|------|-------|
| Fernando | fernando |
| Melisa | melisa |

### Transformación sin alias (nombre de columna feo)

```sql
SELECT LOWER(name) FROM users;
-- La columna se llamará "lower" (poco descriptivo)
```

### Mejorando con alias (`AS`)

```sql
SELECT 
    name,
    LOWER(name) AS nombre_minusculas,
    UPPER(name) AS nombre_mayusculas
FROM users;
```

**Resultado:**

| name | nombre_minusculas | nombre_mayusculas |
|------|-------------------|-------------------|
| Fernando | fernando | FERNANDO |
| Melisa | melisa | MELISA |

> **Importante:** `LOWER()` y `UPPER()` **no modifican** los datos originales en la tabla. Solo afectan cómo se muestran en la consulta.

---

## Longitud de Texto: LENGTH()

### Sintaxis

```sql
SELECT name, LENGTH(name) AS longitud FROM users;
```

### Ejemplo práctico

| name | longitud |
|------|----------|
| Fernando | 8 |
| Melisa | 6 |
| Anastasia | 9 |

### Caso de uso: Filtrar por longitud

```sql
-- Encontrar nombres con más de 7 caracteres
SELECT name, LENGTH(name) AS longitud
FROM users
WHERE LENGTH(name) > 7;
```

> **Tip PostgreSQL (DBA Senior):** `LENGTH()` cuenta caracteres. Para bytes (utf-8 puede ser diferente), existe `OCTET_LENGTH()`. Para strings multibyte (emojis, caracteres chinos), `LENGTH()` cuenta caracteres correctamente.

---

## Valores Constantes y Operaciones Matemáticas

### Constantes en SELECT

```sql
SELECT 
    name,
    20 AS constante,
    'texto fijo' AS etiqueta
FROM users;
```

**Resultado:**

| name | constante | etiqueta |
|------|-----------|----------|
| Fernando | 20 | texto fijo |
| Melisa | 20 | texto fijo |

### Operaciones matemáticas

```sql
SELECT 
    name,
    20 * 2 AS multiplicacion,
    100 / 4 AS division,
    10 + 5 AS suma
FROM users;
```

**Resultado:**

| name | multiplicacion | division | suma |
|------|----------------|----------|------|
| Fernando | 40 | 25 | 15 |
| Melisa | 40 | 25 | 15 |

### Caso de uso real

```sql
-- Calcular IVA (21%) de un precio (ejemplo conceptual)
SELECT 
    precio,
    precio * 0.21 AS iva,
    precio * 1.21 AS precio_con_iva
FROM productos;
```

---

## Concatenación de Texto

### Método 1: Función CONCAT()

```sql
SELECT CONCAT(id, ' - ', name) AS id_nombre FROM users;
```

**Resultado:**

| id_nombre |
|-----------|
| 1 - Fernando |
| 2 - Melisa |

### Método 2: Operador `||` (doble pipe)

```sql
SELECT id || ' - ' || name AS id_nombre FROM users;
```

**Resultado (idéntico a CONCAT):**

| id_nombre |
|-----------|
| 1 - Fernando |
| 2 - Melisa |

### Comparación de métodos

| Método | Sintaxis | Ventaja |
|--------|----------|---------|
| `CONCAT()` | `CONCAT(id, ' - ', name)` | Estándar SQL, ignora NULLs |
| `\|\|` | `id \|\| ' - ' \|\| name` | Más corto, PostgreSQL/estándar SQL |

> **Tip PostgreSQL:** El operador `||` es el original de PostgreSQL y es parte del estándar SQL. `CONCAT()` fue añadido después para compatibilidad con otros motores.

### Ejemplo avanzado: Construir un código de barras

```sql
SELECT 
    name,
    '***' || name || '***' AS con_asteriscos,
    CONCAT('[', id, '] ', UPPER(name)) AS formato_especial
FROM users;
```

**Resultado:**

| name | con_asteriscos | formato_especial |
|------|----------------|------------------|
| Fernando | ***Fernando*** | [1] FERNANDO |
| Melisa | ***Melisa*** | [2] MELISA |

---

## TRIM: Limpiar Espacios en Blanco

### Problema común

```sql
-- Datos con espacios accidentales
-- '  Fernando  ' → espacios al inicio y final
-- 'Melisa   ' → espacios al final
```

### Funciones de limpieza

| Función | Efecto | Ejemplo |
|---------|--------|---------|
| `TRIM(texto)` | Elimina espacios al inicio y final | `'  Fernando  '` → `'Fernando'` |
| `LTRIM(texto)` | Elimina espacios solo a la izquierda (inicio) | `'  Fernando'` → `'Fernando'` |
| `RTRIM(texto)` | Elimina espacios solo a la derecha (final) | `'Fernando  '` → `'Fernando'` |

```sql
-- Limpiar espacios al consultar
SELECT TRIM(name) AS nombre_limpio FROM users;
```

---

## Alias (AS): Renombrar Columnas en Resultados

### Sintaxis

```sql
SELECT expresion AS nombre_alias FROM tabla;
```

### ¿Por qué usar alias?

| Sin alias | Con alias |
|-----------|-----------|
| `LOWER(name)` → columna se llama "lower" | `LOWER(name) AS nombre_minuscula` → nombre descriptivo |
| `id \|\| ' - ' \|\| name` → columna sin nombre claro | `... AS identificador` → nombre significativo |

### Múltiples alias

```sql
SELECT 
    name AS nombre_original,
    LOWER(name) AS minusculas,
    UPPER(name) AS mayusculas,
    LENGTH(name) AS cantidad_caracteres,
    'cliente_' || id AS codigo_cliente
FROM users;
```

---

## Combinación de Funciones

### Ejemplo: Normalizar nombres para búsqueda

```sql
SELECT 
    name AS original,
    LOWER(TRIM(name)) AS nombre_normalizado,
    LENGTH(TRIM(name)) AS longitud_real
FROM users;
```

### Ejemplo: Validación de datos

```sql
SELECT 
    name,
    LENGTH(name) AS longitud,
    CASE 
        WHEN LENGTH(name) > 10 THEN 'Nombre muy largo'
        WHEN LENGTH(name) < 3 THEN 'Nombre muy corto'
        ELSE 'Longitud adecuada'
    END AS validacion
FROM users;
```

---

## Resumen de Funciones Cubiertas

| Función | Propósito | Ejemplo | Resultado |
|---------|-----------|---------|-----------|
| `LOWER()` | Minúsculas | `LOWER('FERNANDO')` | `'fernando'` |
| `UPPER()` | Mayúsculas | `UPPER('fernando')` | `'FERNANDO'` |
| `LENGTH()` | Longitud (caracteres) | `LENGTH('Fernando')` | `8` |
| `CONCAT()` | Concatenar textos | `CONCAT('A','B')` | `'AB'` |
| `\|\|` | Concatenar (operador) | `'A' \|\| 'B'` | `'AB'` |
| `TRIM()` | Eliminar espacios | `TRIM('  Hola  ')` | `'Hola'` |

---

## Frases Clave del Instructor

> *"En lugar del asterisco, ustedes colocarían el ID y el NAME. Ojo que el trailing coma aquí no va."*

> *"Esto no está afectando la base de datos porque es un SELECT. No es un UPDATE, no es un DELETE, no es nada de eso."*

> *"Pueden aplicarle alias. Si no les gusta que diga 'lower', le ponen AS y el nombre que quieran."*

> *"Esto particularmente útil para ahorrarse unas cuantas líneas de código cuando estamos escribiendo procedimientos almacenados y triggers."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Selección específica** | `SELECT col1, col2 FROM tabla` |
| **Transformación sin modificar** | `LOWER()`, `UPPER()`, `LENGTH()`, `TRIM()` |
| **Concatenación** | `CONCAT()` o `\|\|` |
| **Alias** | `AS nombre_personalizado` |
| **Constantes** | `SELECT 20 AS constante` |
| **Operaciones matemáticas** | `SELECT 20 * 2 AS resultado` |
| **Impacto en base de datos** | NINGUNO (solo consulta) |
| **Próxima sesión** | Separación de columnas y actualizaciones combinadas |

---

> **Tip Final del DBA Senior:**
> 
> Las funciones de strings en `SELECT` son tus mejores amigas cuando necesitas:
> - **Reportes**: Formatear datos para presentación
> - **Validaciones**: Verificar calidad de datos sin modificarlos
> - **Migraciones**: Preparar datos para transformación
> - **Depuración**: Entender qué hay realmente en la tabla
> 
> **Diferencia clave que muchos principiantes no entienden:**
> ```sql
> -- Esto NO modifica la tabla
> SELECT UPPER(name) FROM users;
> 
> -- Esto SÍ modifica la tabla
> UPDATE users SET name = UPPER(name);
> ```
> 
> La próxima clase combinaremos todo esto con `UPDATE` para transformar datos permanentemente. Ahí es donde se pone interesante.

