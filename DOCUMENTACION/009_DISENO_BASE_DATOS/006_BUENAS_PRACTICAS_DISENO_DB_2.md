# Buenas Prácticas y Recomendaciones para el Diseño de Bases de Datos (Parte 2)

**Objetivos:**

- Comprender la importancia de separar la base de datos de otros servicios
- Aprender a versionar los cambios en el esquema de base de datos
- Seleccionar tipos de datos y precisiones adecuadas
- Evitar el uso de identificadores de terceros como llaves primarias
- Establecer convenciones de nomenclatura consistentes (singular, inglés, snake_case)

---

## Separar la Base de Datos de Otros Servicios

### Principio fundamental

> *"Debemos de procurar tener nuestra base de datos separada de nuestro backend (vacuum). Un servidor independiente."*

| Arquitectura | Riesgo |
|--------------|--------|
| Base de datos + backend en mismo servidor | Si el backend falla, puede arrastrar la BD |
| Base de datos compartida con múltiples servicios | Un servicio sobrecargado afecta a todos |

### Beneficios de la separación

| Beneficio | Explicación |
|-----------|-------------|
| **Aislamiento de fallos** | Un servicio caído no arrastra la BD |
| **Escalado independiente** | Escalar BD y backend según necesidades diferentes |
| **Seguridad** | Menor superficie de ataque (BD no expone puertos al público) |
| **Rendimiento** | Recursos dedicados, sin competencia |

### Realidad práctica

> *"Hay veces en las que no se dispone de presupuesto para tener esto separado. Pero deben de velar porque estos principios los puedan aplicar."*

| Si no se puede separar físicamente | Alternativa |
|-----------------------------------|-------------|
| Contenedores diferentes (mismo host) | Aislamiento parcial |
| Límites de recursos (cgroups) | Evitar que un servicio acapare todo |
| Priorización de procesos | BD con mayor prioridad |

---

## Versionado de la Base de Datos (Database Migrations)

### Principio

> *"Tratar de mantener el modelado basado en versiones. Cuando hagan cambios, deben poder identificar qué cambió, cómo estaba antes, cuál es la última versión."*

| Herramienta | Propósito |
|-------------|-----------|
| **Flyway** | Migraciones SQL versionadas |
| **Liquibase** | Migraciones declarativas |
| **Alembic** (Python) | Migraciones para SQLAlchemy |
| **pg-migrate** | Migraciones específicas para PostgreSQL |

### Estructura de migraciones

```
migrations/
├── V1__initial_schema.sql
├── V2__add_users_table.sql
├── V3__add_orders_table.sql
├── V4__add_created_at_index.sql
└── V5__alter_users_add_email.sql
```

> *"Si ustedes en un futuro hacen cambios a la base de datos, deberían poder identificar qué cambió."*

---

## Establecer el Tipo y la Precisión Adecuada

### Principio

> *"Procurar tener la precisión necesaria, tal vez un poco más, pero no exagerar."*

### Ejemplos de decisión

| Dato | Tipo incorrecto | Tipo correcto | Razón |
|------|----------------|---------------|-------|
| Porcentaje | `VARCHAR(10)` | `DECIMAL(5,2)` (0.00 a 100.00) | Precisión, cálculos |
| Precio | `REAL` | `DECIMAL(10,2)` | Evitar errores de redondeo |
| Email | `VARCHAR(50)` | `VARCHAR(255)` | Algunos emails son largos |
| Nombre | `VARCHAR(20)` | `VARCHAR(100)` | Nombres pueden ser largos |

### Consideración de costos en la nube

> *"Si suben su base de datos a un servicio en la nube, le van a cobrar por espacio, por transacciones, por lecturas."*

| Plataforma | Cobran por |
|------------|-----------|
| AWS RDS | Espacio de almacenamiento, IOPS |
| Google Cloud SQL | Almacenamiento, lecturas/escrituras |
| Azure SQL | DTU (Database Transaction Units) |
| Neon.tech | Almacenamiento, compute time |

**Conclusión:** Usar el tipo y precisión correctos = ahorrar dinero.

---

## No Confiar en Identificadores de Terceros como PK

### El problema (experiencia real del instructor)

> *"Se nos pidió que el identificador único de nuestro usuario iba a ser el identificador nacional (número de cédula). La gente de migración extranjera decidió cambiar la cédula de identidad en el país. Ahora teníamos dos números más. Esto causó un tremendo problemón."*

### ¿Por qué es un problema?

| Riesgo | Explicación |
|--------|-------------|
| **Cambios externos** | El tercero puede cambiar el formato, longitud, reglas |
| **No controlado** | No tienes poder sobre cómo se generan |
| **Colisiones** | Dos sistemas diferentes podrían generar el mismo ID |
| **Datos nulos** | Puede que no todos los registros tengan el ID |

### La solución

| ✅ Hacer | ❌ Evitar |
|----------|----------|
| Usar `SERIAL`, `IDENTITY` o `UUID` como PK | Usar cédula, pasaporte, SSN como PK |
| Tener el ID externo como columna separada con `UNIQUE` | Depender del ID externo para relaciones |
| Mantener control sobre la generación de IDs | Delegar la unicidad a terceros |

> *"Nada les cuesta tener un identificador correlativo, una secuencia, algo único que ustedes tengan en su poder."*

---

## Separar Diagramas Grandes en Pequeños

### Principio

> *"Si el esquema es muy grande, sepárenlo en pequeños diagramas un poco más digeribles.""

| Beneficio | Explicación |
|-----------|-------------|
| **Legibilidad** | Más fácil de entender por partes |
| **Onboarding** | Nuevos desarrolladores pueden enfocarse en un módulo |
| **Mantenimiento** | Cambios en un módulo no afectan todo el diagrama |

### Ejemplo de separación

```
Diagrama General (vista macro)
├── Módulo de Usuarios
├── Módulo de Facturación
├── Módulo de Inventario
└── Módulo de Reportes
```

---

## Evitar Nombres Reservados

### Principio

> *"Evitar nombres reservados como `user`, `table`, `create`, `join`, `group by`."*

### Nombres reservados comunes

| Palabra reservada | Problema |
|-------------------|----------|
| `user` | Necesita comillas dobles (`"user"`) |
| `order` | Conflicto con `ORDER BY` |
| `group` | Conflicto con `GROUP BY` |
| `table` | Conflicto con `TABLE` |
| `index` | Conflicto con `INDEX` |

### Alternativas

| ❌ Evitar | ✅ Usar |
|----------|---------|
| `user` | `users`, `app_user` |
| `order` | `orders`, `purchase_order` |
| `group` | `groups`, `user_group` |

> *"Muchas veces las bases de datos cuando detectan que están usando una palabra reservada, se los piden que lo pongan entre comillas."*

---

## Los Nombres de Tablas y Columnas son Contratos

### Principio

> *"Los nombres de sus tablas, de sus columnas son contratos. Si ustedes ponen que esto va a ser un nombre, almacenen nombres. Si van a almacenar apellidos, almacenen apellidos."*

| Violación del contrato | Consecuencia |
|------------------------|--------------|
| En `products.name` guardar el precio | Quien lee espera un nombre, obtiene un precio |
| En `users.phone` guardar emails | Confusión, reportes incorrectos |
| En `orders.total` guardar el total sin impuestos | Inconsistencia en cálculos financieros |

> *"Respeten esos contratos. Después no van a querer que en la tabla de productos tengan usuarios."*

---

## La Base de Datos Gobierna Sobre Todo lo Demás

### Principio

> *"Las bases de datos gobiernan sobre todo lo demás. Si ustedes permiten que el backend determine la calidad de la información que van a almacenar, esos son problemas."*

| Quién debe gobernar | Qué significa |
|---------------------|---------------|
| **Base de datos** | Constraints, checks, tipos definen las reglas |
| **Aplicación** | Solo intenta almacenar lo que la BD permite |

### Ejemplo

```sql
-- La base de datos gobierna: no se puede exceder 100 caracteres
ALTER TABLE products ADD COLUMN name VARCHAR(100);

-- Si la aplicación intenta guardar 200 caracteres → ❌ La BD lo rechaza
```

> *"No tenemos que quitar constraints solo para complacer ciertas cosas. La base de datos es quien debería gobernar sobre las demás aplicaciones."*

---

## Singular vs Plural (Debate Clásico)

### Posición del instructor

> *"Se recomienda que las tablas estén en singular. He trabajado en Costa Rica, Honduras, Canadá, y casi todas las bases de datos han sido en plural. Muy pocas han respetado este principio de singular."*

| Argumento a favor de singular | Argumento a favor de plural |
|------------------------------|----------------------------|
| Coherencia con ORM (clase `User` → tabla `user`) | `SELECT * FROM users` suena natural |
| Relaciones 1:1 tienen más sentido | Mayoría de tablas contienen múltiples registros |
| Palabras sin plural (fish, species, series) | Consistente con nombre de colecciones |

### Ejemplo

| Singular | Plural |
|----------|--------|
| `user` | `users` |
| `order` | `orders` |
| `product` | `products` |

### La recomendación práctica

> *"Si ya hay una estructura creada que sigue otro tipo de reglas, sigamos esas reglas. No hay nada peor que: '¿Por qué esto está en plural?' 'Porque aquello está en singular.'"*

**Consistencia > cualquier convención.**

---

## Usar Inglés para Nombres

### ¿Por qué inglés?

| Razón | Explicación |
|-------|-------------|
| **Estándar global** | El inglés es el lenguaje de programación y bases de datos |
| **Equipos internacionales** | Colaboración sin barreras idiomáticas |
| **Documentación** | La mayoría de la documentación está en inglés |
| **Palabras sin plural confuso** | Problemas como "fish" (plural: fish) se evitan |

### Ejemplo

| ❌ Español | ✅ Inglés |
|-----------|----------|
| `usuarios` | `users` |
| `pedidos` | `orders` |
| `productos` | `products` |
| `fecha_creacion` | `created_at` |

> *"No mezclemos ideologías. Si ya empezamos a hacerlo de una manera, mantengamos todo homogéneo."*

---

## Nombres Explícitos vs Redundantes

### Debate: `id` vs `post_id`

| Enfoque | Ejemplo | Pros | Contras |
|---------|---------|------|---------|
| **Simple** | `id` | Menos redundante | En JOINs: `post.id` vs `post_id` (similar) |
| **Explícito** | `post_id` | Autodocumentado | Redundante en tabla `posts` |

### Recomendación

> *"En la llave foránea debe ser una combinación. Por ejemplo, `team_id`, `person_id`. Ya sabemos solo con leerlo a qué hace referencia."*

| Tabla | Columna PK | Columna FK |
|-------|-----------|-----------|
| `posts` | `id` | `post_id` (en otra tabla) |
| `users` | `id` | `user_id` (en otra tabla) |

**Resultado:** `post_id` en `comments` claramente referencia a `posts.id`.

---

## Índices con Nombres Explícitos

### Nomenclatura sugerida

| Tipo de índice | Prefijo | Ejemplo |
|----------------|---------|---------|
| Primary Key | `pk_` | `pk_users` |
| Unique | `uk_` (unique key) | `uk_users_email` |
| Foreign Key | `fk_` | `fk_comments_post_id` |
| Índice normal | `idx_` | `idx_orders_created_at` |
| Índice compuesto | `idx_` + columnas | `idx_posts_user_created` |

> *"PostgreSQL genera claramente esos identificadores cuando usamos llaves primarias y llaves foráneas."*

---

## Consistencia ante Todo

### Principio final

> *"Si ya hay una estructura creada que sigue otro tipo de reglas, sigamos esas reglas. No hay nada peor que mezclar convenciones."*

| Situación | Acción |
|-----------|--------|
| Base de datos nueva | Aplicar todas las recomendaciones |
| Base de datos existente | Seguir la convención existente (aunque no sea la ideal) |
| Migración a nuevas convenciones | Proyecto aparte, planificado, con tiempo |

> *"Cambiar la estructura de la base de datos no es una tarea sencilla. Las repercusiones impactarán todas las aplicaciones conectadas."*

---

## Bibliografía y Recursos Adicionales

| Fuente | Tipo |
|--------|------|
| Documentación oficial de PostgreSQL | Referencia |
| Microsoft SQL Server Best Practices | Guías empresariales |
| Repositorios de GitHub | Ejemplos reales |
| Stack Overflow | Discusiones y casos prácticos |

> *"Aquí les dejo un par de bibliografías. Hay una cantidad enorme de información allá afuera que les va a servir si quieren saber más sobre cómo diseñar bases de datos."*

---

## Frases Clave del Instructor

> *"Si un servicio falla, no esperaríamos que ese servicio se lleve la base de datos también."*

> *"Los nombres de sus tablas y columnas son contratos. Respeten esos contratos."*

> *"La base de datos es quien debería gobernar sobre las demás aplicaciones."*

> *"No hay nada peor que mezclar convenciones: plural, singular, inglés, español, francés."*

> *"Cambiar la estructura de la base de datos no es una tarea sencilla. Las repercusiones impactarán todas las aplicaciones conectadas."**

---

## Resumen Rápido de la Sesión

| Área | Recomendación clave |
|------|---------------------|
| **Separación** | BD en servidor independiente |
| **Versionado** | Migraciones versionadas (Flyway, Liquibase) |
| **Precisión** | Tipos adecuados, ni más ni menos |
| **IDs de terceros** | Nunca como PK (usar como columna UNIQUE) |
| **Nombres reservados** | Evitar `user`, `order`, `group` |
| **Contrato** | Los nombres deben reflejar el contenido |
| **Gobernanza** | La BD gobierna, no la aplicación |
| **Singular/Plural** | Consistencia > cualquier convención |
| **Idioma** | Usar inglés para todo |
| **Consistencia** | Seguir convención existente |

---

> **Tip Final del DBA Senior:**
>
> De todas las recomendaciones, hay dos que considero **absolutamente críticas** y que he visto violar en proyectos que terminaron en desastre:
>
> **1. Nunca usar identificadores de terceros como PK**
>
> ```sql
> -- ❌ Peligroso
> CREATE TABLE citizens (ssn VARCHAR(11) PRIMARY KEY, name TEXT);
>
> -- ✅ Seguro
> CREATE TABLE citizens (
>     id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
>     ssn VARCHAR(11) UNIQUE NOT NULL,
>     name TEXT
> );
> ```
>
> **2. No mezclar convenciones**
>
> ```sql
> -- ❌ Caos
> CREATE TABLE "Usuarios" ("idUsuario" INT, FechaCreacion DATE);
> CREATE TABLE products (ProductId INT, created_at DATE);
> 
> -- ✅ Consistente (elige una y síguela)
> CREATE TABLE users (id BIGINT, created_at TIMESTAMPTZ);
> CREATE TABLE products (id BIGINT, created_at TIMESTAMPTZ);
> ```
>
> **Próxima clase:** Ejercicios prácticos aplicando todas estas recomendaciones en nuestro diseño de base de datos para Medium.