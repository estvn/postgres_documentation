# Índices en el Diseño de Base de Datos — Estrategia y Optimización

**Objetivos:**

- Comprender cuándo y dónde crear índices (no crear índices "por si acaso")
- Identificar columnas candidatas para índices únicos (username, slug, email)
- Implementar índices compuestos (user_id + post_id en claps)
- Diferenciar entre índices UNIQUE y no únicos según caso de uso
- Reconocer que las llaves primarias ya son índices automáticos
- Planificar índices basados en consultas reales, no en suposiciones

---

## La Regla de Oro: No Crear Índices Prematuramente

### Advertencia importante

> *"Si ustedes sienten que no están seguros, no creen índices. No crean mil índices por decir algo, porque los índices terminan consumiendo mucho espacio en la base de datos."*

| Enfoque | Riesgo | Recomendación |
|---------|--------|---------------|
| **Crear índices "por si acaso"** | Espacio desperdiciado, escrituras más lentas | ❌ No hacer |
| **Crear índices basados en consultas reales** | Índices necesarios y útiles | ✅ Hacer |
| **Crear índices después de medir rendimiento** | Decisiones basadas en datos | ✅ Ideal |

> *"Tienen que colocar los índices acorde al nivel de exigencia que vayan teniendo."*

---

## Índices Automáticos (Ya Existentes)

### ¿Qué índices vienen por defecto?

| Elemento | Es índice | ¿Para qué sirve? |
|----------|-----------|------------------|
| **PRIMARY KEY** | ✅ Sí (único) | Búsqueda rápida por ID |
| **UNIQUE constraint** | ✅ Sí (único) | Búsqueda rápida por columna única |
| **FOREIGN KEY** | ❌ No (recomendado crear) | Acelera JOINs y operaciones de integridad |

> *"Todos los llaves primarios ya son índices. Por defecto, son constraints, son únicos, no va a permitir hacer una búsqueda rápida por el ID."*

---

## Índices Únicos (UNIQUE)

### Casos de uso típicos

| Columna | ¿Por qué UNIQUE? | Consideración |
|---------|------------------|---------------|
| `username` | Identificador único para autenticación | Se usa en login → debería tener índice |
| `slug` (URL amigable) | Cada post tiene una URL única | Búsqueda muy frecuente → índice necesario |
| `email` | Identificador único del usuario | Se usa en login/recuperación → índice recomendado |

### Ejemplo en DER

```sql
-- El username debe ser único (autenticación)
username VARCHAR(50) UNIQUE

-- El slug del post debe ser único (URL)
slug VARCHAR(200) UNIQUE
```

---

## Índices Compuestos

### ¿Qué es un índice compuesto?

Índice que abarca **dos o más columnas** en conjunto.

### Ejemplo: Claps en Medium

**Entidad:** Un usuario solo puede dar un clap una vez por post.

```sql
-- Tabla de claps
CREATE TABLE claps (
    user_id BIGINT NOT NULL,
    post_id BIGINT NOT NULL,
    counter INTEGER DEFAULT 1,
    PRIMARY KEY (user_id, post_id)  -- Índice compuesto automático
);
```

### Otros índices en claps

| Consulta | Índice necesario | ¿Por qué? |
|----------|-----------------|-----------|
| "Dar clap a un post" | PK compuesta `(user_id, post_id)` | Ya existe (único) |
| "Total de claps de un post" | Índice en `post_id` (no único) | Sumar contadores |
| "Todos los claps de un usuario" | Índice en `user_id` | Si se consulta frecuentemente |

```sql
-- Índices adicionales en claps
CREATE INDEX idx_claps_post_id ON claps (post_id);        -- Para sumar totales
CREATE INDEX idx_claps_user_id ON claps (user_id);        -- Para historial del usuario
```

---

## Análisis por Tabla

### Tabla: posts

| Columna | ¿Índice? | Tipo | Razón |
|---------|----------|------|-------|
| `id` | ✅ Sí | PRIMARY KEY | Identificador único |
| `slug` | ✅ Sí | UNIQUE | Búsqueda por URL |
| `title` | ⚠️ Opcional | Normal (no único) | Búsquedas de texto (depende) |
| `visible` | ⚠️ Depende | Normal (no único) | Filtrar posts visibles |
| `user_id` | ✅ Sí | Normal (FK) | "Posts de un usuario" |

### Tabla: comments

| Columna | ¿Índice? | Tipo | Razón |
|---------|----------|------|-------|
| `id` | ✅ Sí | PRIMARY KEY | Identificador único |
| `post_id` | ✅ Sí | Normal (FK) | "Comentarios de un post" |
| `user_id` | ⚠️ Opcional | Normal | "Historial de comentarios del usuario" |

### Tabla: lists (listas de lectura)

| Columna | ¿Índice? | Tipo | Razón |
|---------|----------|------|-------|
| `id` | ✅ Sí | PRIMARY KEY | Identificador único |
| `user_id` | ✅ Sí | Normal | "Listas de un usuario" |
| `(user_id, name)` | ✅ Sí | UNIQUE compuesto | Una lista con mismo nombre por usuario |

---

## Estrategia de Índices por Consulta

### Consulta 1: Cargar posts visibles (home page)

```sql
SELECT * FROM posts WHERE visible = true ORDER BY created_at DESC LIMIT 20;
```

| Índice sugerido | Explicación |
|----------------|-------------|
| `(visible, created_at)` | Filtra por visible y ordena por fecha |

### Consulta 2: Posts de un usuario

```sql
SELECT * FROM posts WHERE user_id = 123 ORDER BY created_at DESC;
```

| Índice sugerido | Explicación |
|----------------|-------------|
| `(user_id, created_at)` | Filtra por usuario y ordena por fecha |

### Consulta 3: Búsqueda por slug (URL)

```sql
SELECT * FROM posts WHERE slug = 'mi-post-2024';
```

| Índice sugerido | Explicación |
|----------------|-------------|
| `UNIQUE (slug)` | Búsqueda exacta, solo un resultado |

---

## Decisiones de Índice según el Contexto

### ¿Índice o no índice?

| Pregunta | Si es "sí" → índice | Si es "no" → sin índice |
|----------|---------------------|------------------------|
| ¿Esta columna se usa en `WHERE` frecuentemente? | ✅ Considerar | ❌ Probablemente no |
| ¿Esta columna se usa en `JOIN`? | ✅ Considerar | ❌ Tal vez no |
| ¿Esta columna se actualiza muy seguido? | ❌ Cuidado (costo de mantener) | ✅ Mejor sin índice |
| ¿La tabla es muy pequeña (<1000 filas)? | ❌ Innecesario | ✅ Escaneo completo es rápido |

---

## Ejemplo: Listas de Lectura (Lists)

### Tabla lists

```sql
CREATE TABLE lists (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, name)  -- Índice compuesto único
);
```

### Índices recomendados

```sql
-- Para consultar "todas las listas de un usuario"
CREATE INDEX idx_lists_user_id ON lists (user_id);

-- El UNIQUE (user_id, name) ya cubre búsquedas por combinación
-- No necesita índice adicional en (user_id, name) porque ya existe
```

---

## Cuándo Crear Índices (Proceso Recomendado)

| Fase | Acción | Detalle |
|------|--------|---------|
| **Diseño inicial** | Solo PK y UNIQUE | Índices de integridad |
| **Desarrollo** | Índices en FK | Acelera JOINs |
| **Pruebas** | Monitorear consultas lentas | Identificar cuellos de botella |
| **Optimización** | Crear índices según consultas reales | Basado en evidencia, no suposiciones |

> *"Nosotros ya sabemos que vamos a necesitar consultar por 'posts de un usuario', entonces user_id en posts es un candidato fuerte para índice."*

---

## Síntesis de Índices para Nuestra Base de Datos

| Tabla | Índices recomendados |
|-------|----------------------|
| `users` | `PRIMARY KEY (id)`, `UNIQUE (username)`, `UNIQUE (email)` |
| `posts` | `PRIMARY KEY (id)`, `UNIQUE (slug)`, `INDEX (user_id)`, `INDEX (visible, created_at)` |
| `comments` | `PRIMARY KEY (id)`, `INDEX (post_id)`, `INDEX (user_id)` |
| `claps` | `PRIMARY KEY (user_id, post_id)`, `INDEX (post_id)` |
| `lists` | `PRIMARY KEY (id)`, `UNIQUE (user_id, name)`, `INDEX (user_id)` |
| `list_items` | `PRIMARY KEY (list_id, post_id)`, `INDEX (post_id)` |

---

## Frases Clave del Instructor

> *"Si ustedes sienten que no están seguros, no creen índices. No crean mil índices por decir algo, porque los índices terminan consumiendo mucho espacio."*

> *"Tienen que colocar los índices acorde al nivel de exigencia que vayan teniendo."*

> *"El user name podría ser un candidato para un índice porque se usa para autenticación."*

> *"El slug tiene que ser único también, porque lo vamos a utilizar para llegar rápidamente mediante una URL a un post."*

> *"Los claps: un usuario no puede dar clap dos veces al mismo post, entonces post_id + user_id debe ser un índice compuesto único."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Regla clave** | No crear índices "por si acaso" (consumen espacio) |
| **Índices automáticos** | PRIMARY KEY, UNIQUE constraints |
| **Índice compuesto ejemplo** | `(user_id, post_id)` en claps (único) |
| **Índice no único ejemplo** | `post_id` en claps (para sumar totales) |
| **FK no tienen índice automático** | Recomendado crearlos explícitamente |
| **Estrategia** | Crear índices basados en consultas reales, no suposiciones |
| **Próxima clase** | Exportar diagrama y scripts a la base de datos |

---

> **Tip Final del DBA Senior:**
>
> Una de las preguntas que más recibo es: "¿Cuántos índices debo crear?" Mi respuesta: **Los necesarios, no más.**
>
> **El costo de los índices:**
> | Operación | Sin índice | Con índice |
> |-----------|-----------|------------|
> | `SELECT` (por columna indexada) | Lento | Rápido |
> | `INSERT` / `UPDATE` / `DELETE` | Rápido | Más lento (mantener índice) |
> | Espacio en disco | Menos | Más (puede ser +50%) |
>
> **Mi estrategia práctica:**
> 1. **Empieza solo con PK y UNIQUE**
> 2. **Añade índices en FK** (acelera JOINs)
> 3. **Monitorea consultas lentas** (`pg_stat_statements`)
> 4. **Añade índices según evidencia** (una consulta lenta a la vez)
>
> **Regla práctica:** Si una consulta se ejecuta cientos de veces por segundo y es lenta, indexa. Si se ejecuta una vez al día y es razonablemente rápida, no indexes.
>
> **Próxima clase:** Exportar el diagrama y scripts a la base de datos para tener nuestro sistema funcionando.
