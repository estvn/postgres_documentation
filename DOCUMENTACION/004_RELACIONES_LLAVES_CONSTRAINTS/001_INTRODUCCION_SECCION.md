# Constraints (Restricciones) y Diseño de Base de Datos

**Objetivos:**

- Comprender el concepto de constraints como guardianes de la integridad de datos
- Identificar los diferentes tipos de constraints disponibles en PostgreSQL
- Aprender a crear llaves primarias (PRIMARY KEY), únicas (UNIQUE) y foráneas (FOREIGN KEY)
- Implementar restricciones CHECK para validar rangos o valores específicos
- Diferenciar entre crear constraints vía SQL manual vs interfaz visual
- Establecer reglas de comportamiento para actualizaciones y eliminaciones en cascada

---

## La Filosofía: Basura entra, basura sale

### Principio fundamental

> *"Si ustedes permiten basura en su base de datos, basura es lo que van a obtener."*

| Sin constraints | Con constraints |
|----------------|-----------------|
| Datos inconsistentes | Datos confiables |
| Errores silenciosos | Errores explícitos (la base de datos rechaza datos malos) |
| Reportes incorrectos | Reportes precisos |
| Dependencia del código de aplicación | Integridad garantizada por la base de datos |

> *"La base de datos debe ser la última línea de defensa. No confíes solo en que la aplicación valide correctamente."*

---

## ¿Qué son los Constraints?

### Definición

Los constraints (restricciones) son reglas que imponemos a las columnas o tablas para **prevenir datos inválidos**.

### Tipos de Constraints

| Tipo | Propósito | Ejemplo |
|------|-----------|---------|
| **PRIMARY KEY** | Identificador único de cada fila | `id SERIAL PRIMARY KEY` |
| **FOREIGN KEY** | Relación entre tablas (integridad referencial) | `user_id INT REFERENCES users(id)` |
| **UNIQUE** | Valores no duplicados en una columna | `email VARCHAR(100) UNIQUE` |
| **NOT NULL** | El valor no puede estar vacío | `name VARCHAR(100) NOT NULL` |
| **CHECK** | Condición personalizada | `age INT CHECK (age >= 18)` |
| **EXCLUSION** | Restricciones complejas (avanzado) | Horarios sin solapamiento |

---

## Llaves (Keys)

### ¿Qué son las llaves?

Las llaves son **constraints especializados** que identifican filas de manera única o establecen relaciones.

### Tipos de Llaves

| Tipo de Llave | Características | Ejemplo de Uso |
|---------------|-----------------|----------------|
| **PRIMARY KEY** | Única + NOT NULL, una por tabla | `id` de un usuario |
| **UNIQUE** | Valores únicos, puede haber NULLs | `email`, `username` |
| **FOREIGN KEY** | Referencia a PRIMARY KEY de otra tabla | `country_id` → `countries(id)` |
| **Composite Key** | Llave formada por múltiples columnas | `(user_id, role_id)` |

### Composite Keys (Llaves Compuestas)

```sql
-- Llave primaria compuesta (dos columnas juntas son únicas)
CREATE TABLE user_roles (
    user_id INT REFERENCES users(id),
    role_id INT REFERENCES roles(id),
    PRIMARY KEY (user_id, role_id)
);
```

> *"Las llaves compuestas terminan siendo únicas en su combinación."*

---

## Integridad Referencial: FOREIGN KEY

### ¿Qué pasa cuando se actualiza o elimina una referencia?

| Opción | Comportamiento | Uso típico |
|--------|----------------|------------|
| `ON DELETE NO ACTION` (default) | Error si hay referencias | Datos que no deben perderse |
| `ON DELETE CASCADE` | Elimina también las referencias | Órdenes relacionadas con un cliente |
| `ON DELETE SET NULL` | La referencia se vuelve NULL | Relaciones opcionales |
| `ON DELETE RESTRICT` | Similar a NO ACTION | Protección estricta |
| `ON UPDATE CASCADE` | Actualiza las referencias automáticamente | Cuando cambian los IDs |

### Ejemplo práctico

```sql
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    product_name VARCHAR(100) NOT NULL
);
```

| Acción en `users` | Comportamiento en `orders` |
|-------------------|---------------------------|
| `DELETE FROM users WHERE id = 1` | Elimina TODAS las órdenes de ese usuario |
| `UPDATE users SET id = 10 WHERE id = 1` | Actualiza `user_id` a 10 en todas las órdenes (si se define `ON UPDATE CASCADE`) |

> *"Podemos definir qué queremos que pase cuando una referencia se actualiza o se elimina: que dé error, que lo permita, que ponga NULL, o que haga cascada."*

---

## CHECK: Validaciones Personalizadas

### Propósito

Limitar los valores permitidos en una columna.

### Ejemplos

```sql
-- Rango numérico
age INT CHECK (age >= 18 AND age <= 120)

-- Lista de valores permitidos
status VARCHAR(20) CHECK (status IN ('active', 'inactive', 'pending'))

-- Formato básico (con LIKE)
email VARCHAR(100) CHECK (email LIKE '%@%')
```

### Ejemplo completo

```sql
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) CHECK (price > 0),
    category VARCHAR(50) CHECK (category IN ('electronics', 'clothing', 'books'))
);
```

> *"CHECK permite definir que un campo solo permita ciertos valores, un rango, o valores específicos, con el objetivo de evitar que basura entre en la base de datos."*

---

## Índices (Indexes)

### ¿Qué son?

Los índices mejoran la velocidad de búsqueda, pero no son constraints (no validan datos).

| Tipo de Índice | Propósito | ¿Constraint? |
|----------------|-----------|--------------|
| **Índice único** | Búsqueda rápida + unicidad | ✅ Sí (UNIQUE) |
| **Índice normal** | Búsqueda rápida sin unicidad | ❌ No |
| **Índice compuesto** | Búsqueda por múltiples columnas | ❌ No |

```sql
-- Índice normal (solo velocidad)
CREATE INDEX idx_users_last_name ON users(last_name);

-- Índice único (velocidad + constraint)
CREATE UNIQUE INDEX idx_users_username ON users(username);
```

> *"Índices únicos pueden tener duplicados o no. Ese es el concepto de los índices."*

---

## SQL Manual vs Gestor Visual

### Comparativa

| Aspecto | SQL Manual | Gestor Visual (Table Plus, pgAdmin) |
|---------|-----------|-------------------------------------|
| **Curva de aprendizaje** | Más alta al inicio | Más baja |
| **Control** | Total | Limitado a opciones de la interfaz |
| **Reproducibilidad** | ✅ Scripts versionables en Git | ❌ Los clics no se versionan |
| **Velocidad para tareas simples** | Más lento | Más rápido |
| **Preferencia del instructor** | Enseña primero SQL manual | Luego muestra alternativa visual |

> *"El 60 o 70% de las personas (me animaría a decir un número alto) prefieren hacerlo con gestor visual. Pero primero les enseño mediante query, luego pueden decidir qué es mejor para ustedes."*

### Ejemplo: Crear FOREIGN KEY por SQL

```sql
-- SQL manual
ALTER TABLE orders 
ADD CONSTRAINT fk_orders_users 
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
```

### Ejemplo: Crear FOREIGN KEY visualmente (Table Plus)

1. Click derecho en la tabla `orders`
2. Seleccionar "Edit Table" / "Constraints"
3. Agregar FOREIGN KEY
4. Seleccionar columna `user_id`, tabla `users`, columna `id`
5. Configurar `ON DELETE CASCADE`
6. Guardar

---

## Resumen de Constraints en PostgreSQL

| Constraint | Sintaxis Básica | Ejemplo |
|------------|-----------------|---------|
| **PRIMARY KEY** | `columna SERIAL PRIMARY KEY` | `id SERIAL PRIMARY KEY` |
| **FOREIGN KEY** | `columna INT REFERENCES tabla(col)` | `user_id INT REFERENCES users(id)` |
| **UNIQUE** | `columna tipo UNIQUE` | `email VARCHAR(100) UNIQUE` |
| **NOT NULL** | `columna tipo NOT NULL` | `name VARCHAR(100) NOT NULL` |
| **CHECK** | `CHECK (condición)` | `age INT CHECK (age >= 18)` |

---

## Frases Clave del Instructor

> *"Si ustedes permiten basura en su base de datos, basura es lo que van a obtener."*

> *"Las llaves también terminan siendo un constraint — usualmente son únicas o compuestas."*

> *"Podemos definir qué queremos que pase cuando una referencia se actualiza o se elimina: que dé error, que lo permita, que ponga NULL, o que haga cascada."*

> *"CHECK permite definir que un campo solo permita ciertos valores, un rango, o valores específicos."*

> *"El 60 o 70% de las personas prefieren hacerlo con gestor visual. Pero primero les enseño mediante query."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Filosofía** | "Basura entra, basura sale" — prevenir datos inválidos |
| **PRIMARY KEY** | Identificador único por fila |
| **FOREIGN KEY** | Relación entre tablas (integridad referencial) |
| **UNIQUE** | Valores no duplicados |
| **NOT NULL** | El valor no puede estar vacío |
| **CHECK** | Validación personalizada (rangos, listas, formatos) |
| **Composite Key** | Llave formada por múltiples columnas |
| **Acciones referenciales** | NO ACTION, CASCADE, SET NULL, RESTRICT |
| **Herramientas** | SQL manual (enseñado) + Gestor visual (alternativa) |

---

> **Tip Final del DBA Senior:**
>
> Los constraints son la **segunda capa de defensa** más importante (la primera es un buen diseño de normalización).
>
> **Mi regla de oro para constraints:**
> 1. **Toda tabla debe tener PRIMARY KEY** — es la primera pregunta que hago al revisar un diseño
> 2. **Usa FOREIGN KEYS para relaciones** — sin ellas, la "relacional" no es relacional de verdad
> 3. **CHECK es tu amigo para dominios** — años, estados, rangos de precio, etc.
> 4. **NOT NULL por defecto** — a menos que tengas una buena razón para permitir NULL
> 5. **UNIQUE para identificadores alternativos** — emails, usernames, documentos
>
> **Sobre ON DELETE CASCADE:** Úsalo con cuidado. Es muy conveniente pero puede borrar más de lo que esperas. Yo prefiero `ON DELETE SET NULL` o `ON DELETE RESTRICT` en la mayoría de los casos, y manejar la lógica de limpieza explícitamente desde la aplicación.
>
> **Sobre SQL vs visual:** Aprende SQL manual primero. Cuando tengas que migrar bases de datos entre entornos (dev → staging → producción), podrás versionar scripts `.sql`. Los clicks no se pueden guardar en Git. Esa habilidad te hará valioso en cualquier equipo serio.