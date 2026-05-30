# Diagramas Entidad-Relación (DER) — Lectura, Interpretación y Análisis

**Objetivos:**

- Comprender la utilidad del diagrama entidad-relación en proyectos nuevos y existentes
- Aprender a leer diagramas complejos identificando tablas principales y aisladas
- Reconocer relaciones, tipos de datos, nulabilidad y llaves en un DER
- Utilizar el DER para anticipar qué consultas son posibles
- Exportar diagramas como documentación técnica (PDF, imagen, scripts SQL)

---

## ¿Qué es un Diagrama Entidad-Relación?

> *"Un diagrama entidad-relación es un diagrama en el que se explica cómo estas entidades se relacionan entre sí. Es extremadamente útil."*

### Componentes principales

| Componente | Representación | Propósito |
|------------|----------------|-----------|
| **Entidad (tabla)** | Rectángulo | Representa una tabla en la base de datos |
| **Atributo (columna)** | Lista dentro del rectángulo | Propiedades de la entidad |
| **Relación** | Línea entre tablas | Conexión entre entidades (1:1, 1:N, N:N) |
| **Llave primaria** | Texto subrayado o ícono de llave | Identificador único |
| **Llave foránea** | Texto en itálica o color diferente | Referencia a otra tabla |

---

## Cómo Leer Diagramas Complejos

### Estrategia 1: Identificar tablas principales (más peso)

> *"Busquen las tablas que tienen más peso. Por ejemplo: users, products, orders. Podemos empezar con ellas."*

| Tipo de tabla | Ejemplo | Por qué es principal |
|---------------|---------|---------------------|
| **Entidad principal** | `users`, `products` | Almacenan el negocio central |
| **Tabla de transacciones** | `orders`, `payments` | Conectan entidades principales |
| **Tabla de referencia** | `countries`, `statuses` | Catálogos, son "hojas" en el diagrama |

### Estrategia 2: Buscar tablas aisladas (menos relaciones)

> *"Busquen las tablas que tienen menos relaciones entre sí o las tablas más pequeñas."*

```mermaid
graph LR
    A[users] --- B[orders]
    B --- C[order_items]
    B --- D[payments]
    E[countries] --- A
    F[statuses] --- B
```

En este ejemplo, `countries` y `statuses` son tablas "hoja" (fáciles de entender primero).

### Estrategia 3: Ir de lo simple a lo complejo

| Paso | Enfoque |
|------|---------|
| 1 | Tablas sin relaciones o con pocas |
| 2 | Tablas de catálogo (countries, statuses) |
| 3 | Tablas principales (users, products) |
| 4 | Tablas transaccionales (orders, payments) |
| 5 | Tablas intermedias (N:N) |

> *"No traten de asimilar todo en completo porque les va a levantar la cabeza, se van a estresar."*

---

## Información que un DER Bien Diseñado Te Da

### Lo que puedes identificar fácilmente

| Información | Cómo se ve en el DER |
|-------------|---------------------|
| **Llaves primarias** | Símbolo de llave o texto resaltado |
| **Llaves foráneas** | Línea que conecta una columna con otra tabla |
| **Tipo de relación** | Notación 1:1, 1:N, N:N o extremos (pata de gallo) |
| **Nulabilidad** | `NULL` / `NOT NULL` explícito |
| **Tipo de dato** | `INT`, `VARCHAR`, `TIMESTAMP`, etc. |
| **Índices** | Suele indicarse con ícono de índice |

### Lo que puedes deducir

> *"Cuando sabes cuáles son las relaciones, tu cerebro automáticamente comienza a pensar qué queries posibles vas a poder hacer con estos datos."*

| Relación | Query posible |
|----------|---------------|
| `users` → `orders` (1:N) | "Todos los pedidos de un usuario" |
| `orders` → `order_items` (1:N) | "Todos los productos de un pedido" |
| `products` ↔ `categories` (N:N) | "Todos los productos de una categoría" |

---

## Ejemplo: Analizando un DER Real

### Tabla de usuarios

| Campo | Tipo | Nulable | Observación |
|-------|------|---------|-------------|
| `id` | INTEGER | NOT NULL | PK (llave primaria) |
| `first_name` | VARCHAR(50) | NOT NULL | Obligatorio |
| `last_name` | VARCHAR(50) | NOT NULL | Obligatorio |
| `email` | VARCHAR(100) | NOT NULL | Único (índice) |
| `country_code` | CHAR(2) | NOT NULL | FK a `countries` |

### Lo que deducimos

```sql
-- Podemos consultar usuarios por país
SELECT u.*, c.name 
FROM users u
JOIN countries c ON u.country_code = c.code;
```

---

## Relaciones Muchos a Muchos (N:N) y Tablas Intermedias

### ¿Cómo se ve en el DER?

```mermaid
graph LR
    A[products] --- B[product_categories]
    B --- C[categories]
```

| Tabla | Rol |
|-------|-----|
| `products` | Entidad principal |
| `categories` | Entidad principal |
| `product_categories` | **Tabla intermedia** (resuelve N:N) |

### Importante

> *"Físicamente, aquí crearon una tabla intermedia para mantener esa relación de muchos a muchos."*

---

## Nulabilidad y Tipos de Datos en el DER

### Lo que puedes ver

| Aspecto | Representación | Interpretación |
|---------|----------------|----------------|
| `NOT NULL` | Texto en negrita o marca | El campo es obligatorio |
| `NULL` | Texto normal o sin marca | El campo puede estar vacío |
| `INTEGER` | Número entero | IDs, contadores |
| `REAL` / `DECIMAL` | Número con decimales | Precios, porcentajes |
| `TIMESTAMP` | Fecha y hora | `created_at`, `updated_at` |
| `VARCHAR(n)` | Texto de longitud limitada | Nombres, descripciones cortas |

### Decisiones de diseño

> *"Si estás creando o tienes muchos status, y estos status son altamente editables o modificables para el usuario final, podríamos considerar quitar el número y crear una tabla para tener un mantenimiento del mismo."*

**Ejemplo:**
```sql
-- En lugar de un ENUM o un campo status VARCHAR
CREATE TABLE order_statuses (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    description TEXT
);
-- Luego, orders.status_id FK a order_statuses.id
```

---

## Convenciones de Nomenclatura

### Snake_case (recomendado)

| Tabla/Columna | Forma correcta | Forma incorrecta |
|---------------|----------------|------------------|
| Tabla de usuarios | `users` | `Usuarios`, `tblUsers` |
| Nombre de usuario | `user_name` | `userName`, `UserName` |
| Fecha de creación | `created_at` | `createdAt`, `fecha_creacion` (español) |

### Lo que se ve en el ejemplo

> *"Aquí crearon una tabla que se llama 'Bar Chart' y también tiene un espacio. Aunque se puede poner columnas con espacios, idealmente se prefiere trabajar con snake case."*

**Recomendación:** Usar siempre snake_case (minúsculas con guiones bajos) para tablas y columnas.

---

## Exportación y Documentación

### Lo que debe poder hacer tu herramienta

| Formato de exportación | Uso |
|-----------------------|-----|
| **PDF** | Documentación técnica, presentaciones |
| **Imagen (PNG/JPG)** | Incluir en wikis, documentación rápida |
| **Script SQL** | Generar la base de datos automáticamente |
| **Archivo editable** | Mantener el diagrama versionado (Git) |

### Beneficios

> *"Parte de cualquier documentación técnica que hagas, y si se puede exportar a la base de datos, puedes crear scripts de creación, índices y relaciones, y una vez listo, ejecutas y ya tienes tu punto inicial."*

---

## Recomendaciones Finales

| Recomendación | Explicación |
|---------------|-------------|
| **No reinventes la rueda** | Usa herramientas que exporten SQL |
| **Documenta tu diseño** | El DER es parte de la documentación técnica |
| **Usa nombres semánticos** | Los nombres deben explicar qué representan |
| **Consistencia** | Mantén misma convención en todo el diagrama |
| **Versiona el diagrama** | Guárdalo en Git como cualquier código |

---

## Frases Clave del Instructor

> *"El diagrama entidad-relación es extremadamente útil, especialmente cuando ya saben, tienen que empezar un proyecto de cero o se van a incorporar a un proyecto existente."*

> *"Cuando sabes cuáles son las relaciones, tu cerebro automáticamente comienza a pensar qué queries posibles vas a poder hacer con estos datos."*

> *"No traten de asimilar todo en completo porque les va a levantar la cabeza, se van a estresar."*

> *"Parte de cualquier documentación técnica que hagas, si se puede exportar a PDF, imágenes, o generar scripts de creación, es super útil."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **DER** | Diagrama Entidad-Relación (visualización de tablas y relaciones) |
| **Estrategias de lectura** | Tablas principales → tablas aisladas → relaciones |
| **Información que da** | Tipos de datos, nulabilidad, llaves, relaciones |
| **Convención** | Snake_case, nombres en singular |
| **Exportación** | PDF, imagen, scripts SQL |
| **Próxima clase** | Crear nuestro propio DER con una herramienta práctica |

---

> **Tip Final del DBA Senior:**
>
> El diagrama entidad-relación es el **lenguaje universal** para comunicar la estructura de una base de datos.
>
> **Mi checklist para revisar un DER:**
>
> 1. **¿Cada tabla tiene PK?** (Sí, excepto tablas intermedias que pueden tener PK compuesta)
> 2. **¿Las FK tienen nombres claros?** (`user_id` mejor que `usr`)
> 3. **¿Las relaciones están correctas?** (1:N vs N:N)
> 4. **¿Hay índices en columnas de FK?** (Para rendimiento en JOINs)
> 5. **¿La nomenclatura es consistente?** (snake_case, inglés o español, no mezclar)
>
> **Sobre la legibilidad:** Un DER perfecto es como un mapa de metro. Puede ser complejo, pero con práctica aprendes a leerlo. No te frustres si al principio ves un diagrama enorme y no entiendes nada. Empieza por una tabla, sigue una relación, repite.
>
> **Próxima clase:** Vamos a crear nuestro propio DER para el clon de Medium usando una herramienta práctica. Veremos cómo dibujar tablas, establecer relaciones y exportar scripts SQL.