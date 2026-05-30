# Llaves Primarias Compuestas — Combinaciones Únicas de Múltiples Columnas

**Objetivos:**

- Comprender qué es una llave primaria compuesta (múltiples columnas)
- Diferenciar entre unicidad de columna individual vs combinación de columnas
- Identificar casos de uso prácticos (likes, votaciones, tablas intermedias)
- Implementar llaves compuestas con `PRIMARY KEY (col1, col2)`
- Observar el comportamiento de validación de unicidad combinada

---

## ¿Qué es una Llave Primaria Compuesta?

### Definición

Una llave primaria compuesta es una llave que utiliza **dos o más columnas** para identificar de forma única cada registro.

> *"El objetivo de la llave primaria es identificar el registro de forma única. No significa que cada columna sea única, sino que la combinación de todas ellas es única."*

### Sintaxis

```sql
CREATE TABLE nombre_tabla (
    columna1 tipo_dato,
    columna2 tipo_dato,
    PRIMARY KEY (columna1, columna2)
);
```

---

## Ejemplo Práctico

### Tabla con llave compuesta

```sql
CREATE TABLE user_dual (
    id1 INTEGER,
    id2 INTEGER,
    PRIMARY KEY (id1, id2)
);
```

### ¿Qué significa `PRIMARY KEY (id1, id2)`?

| Interpretación incorrecta | Interpretación correcta |
|---------------------------|------------------------|
| ❌ "id1 debe ser único" | ✅ "La combinación (id1, id2) debe ser única" |
| ❌ "id2 debe ser único" | ✅ "id1 puede repetirse, id2 puede repetirse" |
| ❌ "Cada columna individual es única" | ✅ "Juntos son únicos" |

---

## Demostración de Comportamiento

### Inserciones válidas

```sql
-- Todas estas combinaciones son únicas
INSERT INTO user_dual (id1, id2) VALUES (1, 1);  -- ✅
INSERT INTO user_dual (id1, id2) VALUES (1, 2);  -- ✅
INSERT INTO user_dual (id1, id2) VALUES (2, 1);  -- ✅
INSERT INTO user_dual (id1, id2) VALUES (2, 2);  -- ✅
```

**Resultado en la tabla:**

| id1 | id2 |
|-----|-----|
| 1 | 1 |
| 1 | 2 |
| 2 | 1 |
| 2 | 2 |

### Inserción duplicada (violación)

```sql
-- ❌ Error: (1,2) ya existe
INSERT INTO user_dual (id1, id2) VALUES (1, 2);
```

**Mensaje de error:**
```
ERROR: duplicate key value violates unique constraint "user_dual_pkey"
DETAIL: Key (id1, id2)=(1, 2) already exists.
```

> *"Ya existe esa combinación, y la base de datos me va a marcar un error."*

---

## Casos de Uso Reales

### 1. Sistema de Likes (red social)

```sql
CREATE TABLE post_likes (
    user_id INTEGER,
    post_id INTEGER,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, post_id)
);
```

**Lógica:** Un usuario solo puede dar like a un post una vez.

| user_id | post_id | Significado |
|---------|---------|-------------|
| 1 | 100 | Usuario 1 dio like al post 100 |
| 1 | 200 | Usuario 1 dio like al post 200 |
| 2 | 100 | Usuario 2 dio like al post 100 |

### 2. Inscripciones a cursos

```sql
CREATE TABLE enrollments (
    student_id INTEGER,
    course_id INTEGER,
    enrollment_date DATE DEFAULT CURRENT_DATE,
    PRIMARY KEY (student_id, course_id)
);
```

**Lógica:** Un estudiante no puede inscribirse dos veces al mismo curso.

### 3. Votaciones en comentarios

```sql
CREATE TABLE comment_votes (
    user_id INTEGER,
    comment_id INTEGER,
    vote_type CHAR(1) CHECK (vote_type IN ('U', 'D')), -- Up/Down
    PRIMARY KEY (user_id, comment_id)
);
```

### 4. Inventario por sucursal y producto

```sql
CREATE TABLE store_inventory (
    store_id INTEGER,
    product_id INTEGER,
    quantity INTEGER DEFAULT 0,
    PRIMARY KEY (store_id, product_id)
);
```

---

## Comparativa: Llave Simple vs Compuesta

| Característica | Llave simple (id SERIAL) | Llave compuesta (id1, id2) |
|----------------|--------------------------|----------------------------|
| **Unicidad garantizada** | Una columna | Combinación de columnas |
| **Simplicidad en JOINs** | ✅ Más simple | ⚠️ Requiere múltiples condiciones |
| **Significado semántico** | ❌ Sin significado | ✅ Tiene significado de negocio |
| **Prevención de duplicados** | Solo si la columna es única | Evita duplicados lógicos |
| **Uso típico** | Tablas principales | Tablas intermedias (N:N) |

---

## Nota sobre Índices

> *"Cuando defines una llave primaria compuesta, PostgreSQL crea automáticamente un índice único sobre las columnas especificadas, en el orden dado."*

```sql
-- Esto crea un índice en (id1, id2)
PRIMARY KEY (id1, id2)
```

**Importante para consultas:**

| Consulta | Usa el índice compuesto |
|----------|------------------------|
| `WHERE id1 = 1` | ✅ Sí (usa la primera columna) |
| `WHERE id2 = 2` | ❌ No (no es la primera columna) |
| `WHERE id1 = 1 AND id2 = 2` | ✅ Sí (usa ambas) |

---

## Otras Restricciones de Unicidad

### UNIQUE compuesto (sin ser llave primaria)

```sql
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    UNIQUE (first_name, last_name)  -- No es PK, pero la combinación debe ser única
);
```

### Diferencia entre PK compuesta y UNIQUE compuesto

| Aspecto | PRIMARY KEY (a,b) | UNIQUE (a,b) |
|---------|-------------------|--------------|
| **Unicidad** | ✅ Sí | ✅ Sí |
| **NOT NULL** | ✅ En todas las columnas | ❌ Pueden ser NULL (depende) |
| **Solo una por tabla** | ✅ Sí | ❌ Puede haber múltiples |

---

## Frases Clave del Instructor

> *"Nadie les impide tener una llave primaria compuesta. El objetivo es identificar el registro de forma única."*

> *"No significa que id1 es único ni que id2 es único. Significa que la combinación de ambos no se va a repetir, va a ser única."*

> *"Es particularmente útil en sistemas de likes o en la parte de Airbnb que vamos a hacer más adelante."*

> *"Podemos saber qué persona le dio like a qué cosa. Si la persona le quita el like, usamos la llave compuesta para eliminarlo."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Llave compuesta** | `PRIMARY KEY (col1, col2, ...)` |
| **Significado** | La combinación de columnas debe ser única |
| **No significa** | Que cada columna individual sea única |
| **Caso de uso** | Sistema de likes, inscripciones, tablas intermedias |
| **Ejemplo práctico** | `(user_id, post_id)` para likes |
| **Índice automático** | Se crea sobre la combinación |

---

> **Tip Final del DBA Senior:**
>
> Las llaves compuestas son la herramienta correcta para tablas de relación muchos-a-muchos (tablas puente).
>
> **Mi recomendación para tablas puente:**
> ```sql
> -- Tabla de relación N:N (estudiantes ↔ cursos)
> CREATE TABLE enrollments (
>     student_id BIGINT NOT NULL,
>     course_id BIGINT NOT NULL,
>     enrolled_at TIMESTAMPTZ DEFAULT NOW(),
>     PRIMARY KEY (student_id, course_id),
>     FOREIGN KEY (student_id) REFERENCES students(id),
>     FOREIGN KEY (course_id) REFERENCES courses(id)
> );
> ```
>
> **¿Cuándo usar llave compuesta vs un ID sustituto?**
>
> | Escenario | Llave compuesta | ID sustituto |
> |-----------|----------------|--------------|
> | Tabla puente N:N | ✅ Ideal | ✅ También funciona |
> | La combinación tiene significado | ✅ Sí | ❌ El ID no dice nada |
> | Necesitas que otra tabla referencie esta | ⚠️ Complejo | ✅ Más simple |
>
> **Próxima clase:** Otras formas de generar llaves primarias: UUIDs y secuencias manuales.