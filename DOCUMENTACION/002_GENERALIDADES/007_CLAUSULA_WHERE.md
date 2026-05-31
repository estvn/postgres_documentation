# La Cláusula WHERE y Búsquedas con LIKE

**Objetivos:**

- Comprender el propósito y la versatilidad de la cláusula `WHERE`
- Aplicar `WHERE` en diferentes comandos (`SELECT`, `UPDATE`, `DELETE`)
- Diferenciar entre comillas simples y dobles en SQL (strings vs identificadores)
- Entender el case-sensitivity en PostgreSQL
- Utilizar el operador `LIKE` con comodines (`%` y `_`)
- Reconocer las implicaciones de rendimiento de `LIKE`

---

## La Cláusula WHERE: El Corazón de los Filtros

### Propósito fundamental

> *"La cláusula WHERE le dice a SQL cuáles son los registros que van a ser afectados o seleccionados."*

### Versatilidad: Misma sintaxis, diferentes comandos

| Comando | Rol de WHERE | Ejemplo |
|---------|--------------|---------|
| `SELECT` | Filtra qué registros se muestran | `SELECT * FROM users WHERE name = 'Pedro'` |
| `UPDATE` | Filtra qué registros se modifican | `UPDATE users SET name = 'Alberto' WHERE name = 'Fernando'` |
| `DELETE` | Filtra qué registros se eliminan | `DELETE FROM users WHERE name = 'Melisa 2'` |

> **Tip del instructor:** "El mismo WHERE que ustedes ponen en SELECT es el mismo WHERE que pueden poner en UPDATE y en DELETE. Literalmente es la misma cláusula."

---

## SELECT con WHERE

### Sintaxis básica

```sql
SELECT columnas 
FROM tabla 
WHERE condición;
```

### Ejemplos prácticos con la tabla `users`

```sql
-- Igualdad exacta
SELECT * FROM users WHERE name = 'Pedro';

-- Diferente caso (mayúscula vs minúscula)
SELECT * FROM users WHERE name = 'pedro';  -- Posiblemente 0 resultados
```

### Verificación previa para UPDATE/DELETE

> *"Cuando ustedes van a hacer actualizaciones y eliminaciones, pueden ejecutar parcialmente el query. Es como que ustedes solo seleccionaran la línea del WHERE para verificar."*

**Procedimiento seguro:**

```sql
-- Paso 1: Verificar qué registros serán afectados
SELECT * FROM users WHERE name = 'Fernando';

-- Paso 2: Si es correcto, ejecutar el UPDATE/DELETE
UPDATE users SET name = 'Alberto' WHERE name = 'Fernando';

-- Paso 3: Verificar el resultado
SELECT * FROM users WHERE name = 'Alberto';
```

---

## Case Sensitivity en PostgreSQL

### ¿Es sensible a mayúsculas/minúsculas?

**Respuesta corta:** Sí, por defecto, PostgreSQL es **case-sensitive**.

### Demostración

| Dato en tabla | Consulta | ¿Coincide? |
|---------------|----------|-------------|
| `Pedro` | `WHERE name = 'Pedro'` | ✅ Sí |
| `Pedro` | `WHERE name = 'pedro'` | ❌ No |
| `MELISA` | `WHERE name = 'Melisa'` | ❌ No |

### Estrategias para manejar case sensitivity

| Estrategia | Cómo funciona | Pros | Contras |
|------------|---------------|------|---------|
| **Almacenar todo en mayúsculas** | `PEDRO`, `MELISA` | Búsquedas exactas simples | Pierde formato original |
| **Almacenar todo en minúsculas** | `pedro`, `melisa` | Mismo beneficio | Igual problema de formato |
| **Usar `ILIKE` (PostgreSQL)** | `WHERE name ILIKE 'pedro'` | Insensible a mayúsculas | PostgreSQL específico |
| **Usar `LOWER()`** | `WHERE LOWER(name) = LOWER('Pedro')` | Estándar SQL | Puede no usar índices |

```sql
-- ILIKE (solo PostgreSQL)
SELECT * FROM users WHERE name ILIKE 'pedro';  -- Encuentra 'Pedro', 'PEDRO', 'pedro'

-- LOWER() (estándar SQL)
SELECT * FROM users WHERE LOWER(name) = LOWER('Pedro');
```

> **Tip PostgreSQL (DBA Senior):** En sistemas donde trabajo, a menudo almaceno nombres en una columna "normalizada" (ej. `name_normalized` generada automáticamente con `LOWER(name)`) con un índice, para búsquedas case-insensitive rápidas. Pero para aprendizaje, `ILIKE` está perfecto.

---

## Comillas: Simples vs Dobles

### La regla de oro

| Tipo de comilla | Uso en SQL | Ejemplo |
|-----------------|------------|---------|
| **Comillas simples (`'`)** | Strings (valores de texto) | `WHERE name = 'Pedro'` |
| **Comillas dobles (`"`)** | Identificadores (tablas, columnas con nombres especiales) | `SELECT * FROM "users"` |

### Error común

```sql
-- ❌ INCORRECTO: PostgreSQL interpreta "Pedro" como un identificador (tabla/columna)
SELECT * FROM users WHERE name = "Pedro";
-- ERROR: column "Pedro" does not exist

-- ✅ CORRECTO: Comillas simples para valores de texto
SELECT * FROM users WHERE name = 'Pedro';
```

> **Nota:** MySQL es más permisivo y acepta ambos en algunos contextos. PostgreSQL es estricto — las comillas dobles son SOLO para identificadores.

---

## Operador LIKE: Búsquedas Parciales

### Sintaxis

```sql
SELECT * FROM tabla 
WHERE columna LIKE 'patrón';
```

### Comodines

| Comodín | Significado | Ejemplo | Coincidencias |
|---------|-------------|---------|---------------|
| `%` | Cero o más caracteres | `'Mel%'` | Melisa, Melisa2, Mel |
| `_` (guión bajo) | Exactamente un carácter | `'M_lisa'` | Melisa, Malisa, Milisa |

### Ejemplos prácticos

#### 1. Nombres que empiezan con "Mel"

```sql
SELECT * FROM users WHERE name LIKE 'Mel%';
```

| name |
|------|
| Melisa |
| Melisa 2 |
| Melisa 3 |
| Melisa 4 |

#### 2. Nombres que contienen la letra "a"

```sql
SELECT * FROM users WHERE name LIKE '%a%';
```

#### 3. Nombres que terminan con "sa"

```sql
SELECT * FROM users WHERE name LIKE '%sa';
```

| name |
|------|
| Melisa |
| Melisa 2 |
| Melisa 3 |
| Melisa 4 |

#### 4. Nombres de exactamente 3 caracteres

```sql
SELECT * FROM users WHERE name LIKE '___';  -- Tres guiones bajos
```

---

## Combinaciones Avanzadas de LIKE

### Patrones comunes

| Necesidad | Patrón LIKE | Ejemplo | Coincidencia |
|-----------|-------------|---------|--------------|
| Empieza con... | `'J%'` | `'J%'` | Juan, José, Julia |
| Termina con... | `'%ez'` | `'%ez'` | Gómez, Fernández |
| Contiene... | `'%ar%'` | `'%ar%'` | Carlos, Martha |
| Segunda letra específica | `'_e%'` | `'_e%'` | Melisa, Fernando |
| Exactamente N caracteres | `'___'` (N veces) | `'___'` | Ana, Luz, Max |

### Ejemplo: Búsqueda insensible a mayúsculas con LIKE

```sql
-- LIKE es case-sensitive
SELECT * FROM users WHERE name LIKE 'mel%';  -- No encuentra "Melisa"

-- Solución 1: ILIKE (PostgreSQL)
SELECT * FROM users WHERE name ILIKE 'mel%';  -- Encuentra "Melisa"

-- Solución 2: LOWER()
SELECT * FROM users WHERE LOWER(name) LIKE 'mel%';
```

---

## Implicaciones de Rendimiento de LIKE

### ¿Por qué LIKE puede ser lento?

| Patrón LIKE | ¿Usa índice? | Rendimiento |
|-------------|--------------|-------------|
| `'texto%'` | ✅ Sí (índice B-tree estándar) | Rápido |
| `'%texto'` | ❌ No | Lento en tablas grandes |
| `'%texto%'` | ❌ No | Más lento aún |

> **Tip del instructor:** "El LIKE puede ser un poco lento. Obviamente no se va a notar en una base pequeña, pero tengan presente eso."

### ¿Cuándo preocupa?

| Volumen de datos | Impacto de `LIKE '%texto%'` |
|-----------------|----------------------------|
| < 10,000 filas | Imperceptible |
| 100,000 - 1M filas | Notable (segundos) |
| > 1M filas | Potencialmente problemático (decenas de segundos) |

### Alternativas para búsquedas complejas

| Necesidad | Solución avanzada |
|-----------|-------------------|
| Búsqueda de texto completo | PostgreSQL Full-Text Search (`tsvector`/`tsquery`) |
| Búsqueda aproximada | Trigramas (`pg_trgm`) |
| Autocompletado | Índices con `LIKE 'texto%'` (rápido) |

---

## Ejercicios para Practicar (Tarea del Instructor)

> *"Les voy a dejar que ustedes se pongan a jugar con esto. Traten de hacer queries con la data que tienen a mano."*

### Preguntas guía

| # | Pregunta | Solución (patrón LIKE) |
|---|----------|------------------------|
| 1 | ¿Cómo encuentro todos los nombres que empiezan con M? | `LIKE 'M%'` |
| 2 | ¿Cómo encuentro todos los nombres que terminan con a? | `LIKE '%a'` |
| 3 | ¿Cómo encuentro "melisa" sin importar mayúsculas? | `ILIKE 'melisa'` o `LIKE 'Melisa'` exacto |
| 4 | ¿Cómo encuentro nombres de 5 letras? | `LIKE '_____'` (5 guiones bajos) |
| 5 | ¿Cómo encuentro nombres que contienen "li"? | `LIKE '%li%'` |

### Desafío extra

> *"¿Qué pasaría si ustedes quieren encontrar 'melisa' pero no saben si la primera letra está en mayúscula o minúscula?"*

**Soluciones:**
```sql
-- Opción 1: ILIKE (PostgreSQL)
WHERE name ILIKE 'melisa'

-- Opción 2: Múltiples condiciones con OR
WHERE name = 'Melisa' OR name = 'melisa' OR name = 'MELISA'

-- Opción 3: LOWER()
WHERE LOWER(name) = 'melisa'
```

---

## Resumen de Sintaxis

| Operador/Comodín | Significado | Ejemplo |
|------------------|-------------|---------|
| `=` | Igualdad exacta | `name = 'Pedro'` |
| `<>` o `!=` | Diferente | `name <> 'Pedro'` |
| `LIKE` | Coincidencia con patrón | `name LIKE 'Mel%'` |
| `%` | Cualquier cantidad de caracteres | `'%a%'` (contiene 'a') |
| `_` | Exactamente un carácter | `'___'` (3 caracteres) |
| `ILIKE` | LIKE insensible a mayúsculas (PostgreSQL) | `name ILIKE 'mel%'` |

---

## Frases Clave del Instructor

> *"Literalmente ustedes pueden ingeniarse cualquier condición para seleccionar registros."*

> *"Cuando ustedes van a hacer actualizaciones y eliminaciones, pueden ejecutar parcialmente el query. Es como que ustedes solo seleccionaran la línea del WHERE para verificar."*

> *"Si ustedes lo ponen con comillas dobles, aquí está haciendo referencia a una tabla que se llama Pedro. Tienen que ponerlo con comillas simples."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Comando principal** | `WHERE` (filtro) |
| **Case sensitivity** | PostgreSQL es case-sensitive por defecto |
| **Comillas simples** | Para strings/valores (`'Pedro'`) |
| **Comillas dobles** | Para identificadores (`"users"`) |
| **Operador LIKE** | Búsquedas parciales con comodines |
| **Comodín %** | Cero o más caracteres |
| **Comodín _** | Exactamente un carácter |
| **ILIKE (PostgreSQL)** | LIKE insensible a mayúsculas |
| **Advertencia** | `LIKE '%texto%'` puede ser lento en tablas grandes |
| **Próxima sesión** | DELETE y ejercicios integradores |

---

> **Tip Final del DBA Senior:** 
> 
> La cláusula `WHERE` es probablemente el concepto más importante después del propio `SELECT`. Un DBA experto se distingue por su capacidad para escribir condiciones `WHERE` precisas y eficientes.
> 
> **Reglas que uso todos los días:**
> 1. Siempre verifico el `WHERE` con un `SELECT` antes de un `UPDATE` o `DELETE`
> 2. En producción, nunca ejecuto un `UPDATE` o `DELETE` sin transacción explícita
> 3. Para `LIKE`, prefiero `'texto%'` cuando es posible (usa índices)
> 4. En tablas grandes, evito `LIKE '%texto%'` a menos que sea necesario
> 
> **Práctica recomendada:** Tomen la tabla `users` que tienen (con nombres como Melisa 1, 2, 3, 4) y escriban consultas para:
> - Encontrar solo los que tienen números al final
> - Encontrar los que NO tienen números
> - Encontrar los que empiezan con vocal
> - Encontrar los que terminan en vocal
> 
> La experimentación es la mejor maestra.