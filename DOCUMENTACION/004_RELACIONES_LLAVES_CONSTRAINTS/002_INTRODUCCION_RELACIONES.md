# Introducción a las Relaciones en Bases de Datos (Uno a Uno, Uno a Muchos, Muchos a Muchos)

**Objetivos:**

- Comprender que la mayoría de las bases de datos tienen múltiples tablas relacionadas
- Identificar los tipos de relaciones: uno a uno, uno a muchos, muchos a muchos
- Reconocer relaciones recursivas (una tabla relacionada consigo misma)
- Entender el concepto de tabla intermedia en relaciones muchos a muchos
- Visualizar un esquema de base de datos real (países, ciudades, idiomas)

---

## La Realidad: Bases de Datos con Múltiples Tablas

> *"Me atrevería a decir que el 99.99% de las bases de datos constan de más de una tabla. Cuando tenemos más de una tabla, ahí es donde entra el tema de las relaciones."*

### ¿Por qué múltiples tablas?

| Problema con una sola tabla | Solución con múltiples tablas |
|----------------------------|-------------------------------|
| Datos repetidos (ej. país una y otra vez) | Tabla de países aparte, referenciada por ID |
| Dificultad para actualizar | Un solo lugar para actualizar |
| Inconsistencia de datos | Reglas claras (llaves foráneas) |
| Desperdicio de espacio | Normalización |

---

## Tipos de Relaciones

### Resumen General

| Tipo de relación | Descripción | Ejemplo | Símbolo común |
|-----------------|-------------|---------|---------------|
| **Uno a uno (1:1)** | Un registro de A se relaciona con un registro de B | Estudiante → Información de contacto | 1 ─── 1 |
| **Uno a muchos (1:N)** | Un registro de A se relaciona con muchos de B | Cliente → Órdenes | 1 ─── ∞ |
| **Muchos a muchos (N:N)** | Muchos registros de A con muchos de B | Estudiantes ↔ Clases | ∞ ─── ∞ |
| **Recursiva** | Una tabla se relaciona consigo misma | Usuario → Usuario que lo modificó | 1 ─── ∞ (a sí misma) |

---

## Relación Uno a Uno (1:1)

### Definición

> *"Un registro en la tabla de estudiantes y un registro en la tabla de contact_info. No necesariamente todos los estudiantes tienen contact_info, pero si existe, solo hay uno."*

### Ejemplo

```
┌─────────────┐         ┌─────────────┐
│  students   │         │ contact_info│
├─────────────┤         ├─────────────┤
│ id (PK)     │ 1 ─── 1 │ student_id  │
│ name        │         │ phone       │
│ email       │         │ address     │
└─────────────┘         └─────────────┘
```

### ¿Cuándo usar uno a uno?

| Caso de uso | Razón |
|-------------|-------|
| Datos sensibles (separar por seguridad) | Acceso restringido a ciertas columnas |
| Datos opcionales (no todos tienen) | Evitar NULLs en la tabla principal |
| Campos grandes (BLOB, TEXT largos) | Optimizar rendimiento de consultas frecuentes |

### Ejemplo SQL

```sql
-- Tabla principal
CREATE TABLE students (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100)
);

-- Tabla de contacto (opcional)
CREATE TABLE contact_info (
    id SERIAL PRIMARY KEY,
    student_id INTEGER UNIQUE REFERENCES students(id),
    phone VARCHAR(20),
    address TEXT
);
```

> **Nota:** `UNIQUE` en `student_id` garantiza que ningún estudiante tenga más de un registro en `contact_info`.

---

## Relación Uno a Muchos (1:N)

### Definición

> *"Un cliente puede tener muchas órdenes. Obviamente, una orden pertenece a un cliente."*

### Ejemplo del mundo real

```
┌─────────────┐         ┌─────────────┐
│  customers  │         │   orders    │
├─────────────┤         ├─────────────┤
│ id (PK)     │ 1 ─── ∞ │ customer_id │
│ name        │         │ order_date  │
│ email       │         │ total       │
└─────────────┘         └─────────────┘
```

### Cómo identificarlo en español

> *"Si puedes decir 'un cliente tiene muchas órdenes' y 'una orden pertenece a un cliente', es uno a muchos."*

### Ejemplos cotidianos

| Tabla principal | Tabla relacionada | Frase |
|-----------------|-------------------|-------|
| Cliente | Órdenes | Un cliente tiene muchas órdenes |
| Categoría | Productos | Una categoría tiene muchos productos |
| Autor | Libros | Un autor puede escribir muchos libros |
| País | Ciudades | Un país tiene muchas ciudades |

### Ejemplo SQL

```sql
-- Tabla principal (uno)
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100)
);

-- Tabla relacionada (muchos)
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(id),
    order_date DATE,
    total DECIMAL(10,2)
);
```

---

## Relación Recursiva (Auto-relación)

### Definición

> *"Una relación entre una tabla y sí misma. Por ejemplo, en una tabla de usuarios, almacenar qué usuario modificó a otro usuario."*

### Ejemplo

```
┌─────────────┐
│   users     │
├─────────────┤
│ id (PK)     │
│ name        │
│ modified_by │ ──┐ (referencia a id de otro usuario)
└─────────────┘   │
      ↑           │
      └───────────┘
```

### Ejemplo práctico

```sql
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    created_by INTEGER REFERENCES users(id),  -- Quién creó este usuario
    updated_by INTEGER REFERENCES users(id)   -- Quién lo actualizó por última vez
);
```

### Casos de uso

| Escenario | Explicación |
|-----------|-------------|
| Auditoría | Saber qué administrador creó/modificó un usuario |
| Jerarquía | Reportar a quién (en una estructura organizacional) |
| Árboles | Estructuras de categorías (categoría padre → categorías hijas) |

---

## Relación Muchos a Muchos (N:N)

### Definición

> *"Muchos estudiantes pueden estar en muchas clases. Muchas clases pueden tener muchos estudiantes."*

### La tabla intermedia (puente)

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  students   │     │ enrollments │     │   classes   │
├─────────────┤     ├─────────────┤     ├─────────────┤
│ id (PK)     │ 1 ───│ student_id  │     │ id (PK)     │
│ name        │     │ class_id    │─── ∞│ name        │
└─────────────┘     └─────────────┘     └─────────────┘
                           │
                    (tabla intermedia)
```

### ¿Por qué muchos dicen que "no existe"?

> *"Muchos a muchos no es más que una relación de uno a muchos y de muchos a uno."*

| Desde students → enrollments | Desde enrollments → classes |
|-----------------------------|----------------------------|
| Un estudiante tiene muchas inscripciones (1:N) | Muchos estudiantes (enrollments) pertenecen a una clase (N:1) |

### Ejemplo SQL

```sql
-- Tabla estudiantes
CREATE TABLE students (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100)
);

-- Tabla clases
CREATE TABLE classes (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100)
);

-- Tabla intermedia (enrollments)
CREATE TABLE enrollments (
    student_id INTEGER REFERENCES students(id),
    class_id INTEGER REFERENCES classes(id),
    enrollment_date DATE,
    PRIMARY KEY (student_id, class_id)  -- Llave primaria compuesta
);
```

### Ejemplos del mundo real

| Tabla A | Tabla B | Tabla intermedia |
|---------|---------|------------------|
| Estudiantes | Clases | Inscripciones (enrollments) |
| Productos | Categorías | Productos_Categorías |
| Usuarios | Roles | Usuarios_Roles |
| Médicos | Pacientes | Citas (appointments) |

---

## Caso Práctico: Base de Datos de Países

### Esquema que usaremos

```
┌─────────────┐     ┌─────────────┐
│  countries  │     │   cities    │
├─────────────┤     ├─────────────┤
│ id (PK)     │ 1 ───│ country_id  │ (FK)
│ name        │  ∞   │ name        │
│ code        │     │ population  │
└─────────────┘     └─────────────┘
       │
       │ 1
       │
       ∞
┌─────────────┐
│country_lang │
├─────────────┤
│ country_id  │ (FK)
│ language    │
│ official    │
└─────────────┘
```

### Relaciones identificadas

| Relación | Tipo | Explicación |
|----------|------|-------------|
| countries → cities | Uno a muchos | Un país tiene muchas ciudades |
| countries → country_lang | Uno a muchos | Un país tiene varios idiomas |

> *"Quien determina la estructura de la base de datos es el requerimiento del software que estemos creando. No hay obligatoriedad de usar secuencias o UUIDs. Es la necesidad y cómo se va a consumir la información lo que determina las llaves."*

---

## Resumen Visual de Relaciones

```
┌─────────────────────────────────────────────────────────────────┐
│                      TIPOS DE RELACIONES                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Uno a uno (1:1)      Estudiantes ──── Contacto                 │
│                                                                  │
│  Uno a muchos (1:N)   Cliente ──────┬── Orden 1                  │
│                                     ├── Orden 2                  │
│                                     └── Orden 3                  │
│                                                                  │
│  Muchos a muchos (N:N) Estudiantes ─┬── Enrollments ── Clase A   │
│                                     ├── Enrollments ── Clase B   │
│                                     └── Enrollments ── Clase C   │
│                                                                  │
│  Recursiva            Usuario A ── modificó ── Usuario B         │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## Frases Clave del Instructor

> *"El 99.99% de las bases de datos consta de más de una tabla. Cuando tenemos más de una tabla, ahí es donde entra el tema de las relaciones."*

> *"Las relaciones en sí no garantizan que en la tabla secundaria vayas a tener datos."*

> *"Cuando estás hablando en español, tu cerebro automáticamente sabe cómo identificar la relación. 'Un cliente tiene muchas órdenes'."*

> *"Muchos a muchos, muchos consideran que no existe realmente porque no es más que una relación de uno a muchos y muchos a uno."*

> *"Quien determina la estructura de la base de datos es el requerimiento del software. No hay obligatoriedad de usar secuencias o UUIDs."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Uno a uno (1:1)** | Un registro de A con un registro de B (ej. estudiante → contacto) |
| **Uno a muchos (1:N)** | Un registro de A con muchos de B (ej. cliente → órdenes) |
| **Muchos a muchos (N:N)** | Requiere tabla intermedia (ej. estudiantes ↔ clases) |
| **Recursiva** | Tabla relacionada consigo misma (ej. usuario → usuario que lo modificó) |
| **Llave primaria** | Identifica un registro de forma única |
| **Llave foránea (FK)** | Referencia a una llave primaria de otra tabla |
| **Próxima clase** | Llaves primarias, foráneas y cómo implementar relaciones en PostgreSQL |

---

> **Tip Final del DBA Senior:**
>
> Identificar relaciones es la habilidad más importante en el diseño de bases de datos. Antes de escribir una línea de SQL, debes poder responder:
>
> 1. **¿Qué entidades tengo?** (usuarios, productos, órdenes, etc.)
> 2. **¿Cómo se relacionan?** (¿un usuario tiene muchas órdenes? ¿un producto pertenece a una categoría?)
> 3. **¿Qué tipo de relación es?** (1:1, 1:N, N:N)
>
> **Regla práctica:**
> - Si la frase dice "tiene muchos" → probablemente 1:N
> - Si la frase dice "pertenece a" → probablemente N:1 (el inverso de 1:N)
> - Si la frase dice "muchos a muchos" → necesitas tabla intermedia
> - Si los datos son muy sensibles u opcionales → considera 1:1
>
> **Próxima clase:** Llaves primarias (PK) y llaves foráneas (FK) — cómo se implementan estas relaciones en SQL.