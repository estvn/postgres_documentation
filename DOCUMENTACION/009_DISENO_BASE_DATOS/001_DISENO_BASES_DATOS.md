# Diagramas Entidad-Relación (DER) — Diseño de Bases de Datos desde Cero

**Objetivos:**

- Comprender la importancia del diagrama entidad-relación en el diseño de bases de datos
- Aprender a leer e interpretar diagramas complejos sin sentirse abrumado
- Identificar las tablas principales y las relaciones en un sistema
- Conocer herramientas para crear diagramas entidad-relación
- Iniciar el diseño práctico de una base de datos (clon de Medium)

---

## ¿Por qué un Diagrama Entidad-Relación?

### El problema

Cuando inicias un proyecto nuevo o te unes a uno existente, la base de datos puede tener decenas o cientos de tablas interconectadas.

> *"Puede pasar varios días, meses o quizás nunca tengan el diagrama. Pero en el caso de que lo tengan, no se tienen que asustar. Puede ser muy complejo, enredado y difícil de leer."*

### La solución: El DER (Diagrama Entidad-Relación)

Un DER es una representación visual de las tablas, sus columnas y las relaciones entre ellas.

| Beneficio | Explicación |
|-----------|-------------|
| **Visión global** | Entiendes toda la estructura de un vistazo |
| **Documentación** | Sirve como referencia para nuevos desarrolladores |
| **Planificación** | Permite detectar problemas de diseño antes de codificar |
| **Comunicación** | Facilita discusiones sobre la estructura de datos |

---

## Cómo Abordar Diagramas Complejos

### Estrategia recomendada

> *"No traten de asimilar todo en completo porque les va a levantar la cabeza, se van a estresar y african. Tienen que ir poco a poco."*

### Pasos para entender un diagrama grande

| Paso | Acción | Ejemplo |
|------|--------|---------|
| 1 | **Identifica la tabla principal** | En facturación: `invoices` o `orders` |
| 2 | **Busca tablas más pequeñas o aisladas** | Tablas de catálogo, configuraciones |
| 3 | **Comienza por relaciones 1:1** | Más simples de entender |
| 4 | **Luego relaciones 1:N** | Las más comunes |
| 5 | **Finalmente N:N** | Requieren tablas intermedias |

> *"Busquen ya sea las tablas más pequeñas, más separadas, y vayan de poquito a poquito."*

### Analogía útil

Un diagrama grande es como un rompecabezas. No intentes armarlo todo de una vez. Empieza por las esquinas (tablas aisladas) y los bordes (tablas principales).

---

## Lo que un DER te Permite Saber

| Pregunta | El DER responde |
|----------|-----------------|
| ¿Qué consultas son posibles? | Puedes ver qué tablas están relacionadas |
| ¿Qué datos puedo extraer? | Ves todas las columnas disponibles |
| ¿Qué restricciones hay? | Ves llaves primarias, foráneas, unique |
| ¿Qué operaciones no son directas? | Si no hay relación, requiere trabajo extra |

> *"Ustedes van a saber qué queries son posibles de hacer, qué cosas pueden solicitar, qué cosas no son posibles de extraer, o qué otra información adicional van a necesitar."*

---

## Herramientas para Crear DER

### Opciones populares

| Herramienta | Tipo | Pros | Contras |
|-------------|------|------|---------|
| **draw.io** | Gratuito (online/offline) | Fácil, integración con Google Drive | No exporta SQL directamente |
| **dbdiagram.io** | Gratuito (online) | Sintaxis simple, exporta SQL | Solo online |
| **pgAdmin** | Integrado con PostgreSQL | Ya lo tienes | Visualización básica |
| **DBeaver** | Gratuito (open source) | ER diagram desde base existente | Curva de aprendizaje |
| **TablePlus** | Pago (trial) | Bonito, integrado | Limitado en versión gratuita |
| **MySQL Workbench** | Gratuito | Potente, exporta SQL | Solo MySQL, pesado |
| **Lucidchart** | Freemium | Muy profesional | Pago para funciones avanzadas |

### Recomendación del instructor

> *"Les voy a dar un ejemplo gratuito para que les pueda servir, el cual exporta los scripts de creación para que ustedes no tengan que reinventar la rueda una y otra vez."*

---

## Buenas Prácticas al Diseñar un DER

| Práctica | ¿Por qué? |
|----------|-----------|
| **Nombres en singular** | `user` en lugar de `users` (consistencia con la lógica de entidad) |
| **snake_case para columnas** | `created_at`, `first_name` (estándar en PostgreSQL) |
| **Toda tabla debe tener PK** | Identificador único para cada registro |
| **Documentar relaciones** | Indicar si es 1:1, 1:N o N:N |
| **Usar colores o grupos** | Ayuda a organizar visualmente módulos |

---

## Nuestro Proyecto: Clon de Medium

### ¿Qué vamos a diseñar?

Medium es una plataforma de publicación de artículos. Las funcionalidades principales:

| Funcionalidad | Entidades involucradas |
|---------------|----------------------|
| Usuarios | `users` |
| Artículos | `posts`, `users` |
| Comentarios | `comments`, `users`, `posts` |
| Likes/Claps | `claps`, `users`, `posts` |
| Temas/Categorías | `topics`, `posts` (relación N:N) |
| Seguimiento de autores | `follows` (relación recursiva o entre usuarios) |

### Estructura básica (plan inicial)

```
┌─────────────┐       ┌─────────────┐       ┌─────────────┐
│   users     │       │    posts    │       │  comments   │
├─────────────┤       ├─────────────┤       ├─────────────┤
│ id (PK)     │◄──────│ author_id   │       │ id (PK)     │
│ username    │       │ id (PK)     │       │ post_id     │
│ email       │       │ title       │       │ user_id     │
│ password    │       │ content     │       │ content     │
│ created_at  │       │ created_at  │       │ created_at  │
└─────────────┘       └─────────────┘       └─────────────┘
                           │
                           │ (relación N:N)
                           ▼
                    ┌─────────────┐
                    │   topics    │
                    ├─────────────┤
                    │ id (PK)     │
                    │ name        │
                    └─────────────┘
                           ▲
                           │
                    ┌─────────────┐
                    │post_topics  │ (tabla intermedia)
                    ├─────────────┤
                    │ post_id     │
                    │ topic_id    │
                    └─────────────┘
```

---

## Consideraciones al Elegir Herramienta

| Criterio | Pregunta clave |
|----------|----------------|
| **Exportación SQL** | ¿Puede generar los scripts de creación? |
| **Colaboración** | ¿Puede compartirse con el equipo? |
| **Versionado** | ¿Se puede guardar en Git (como archivo de texto)? |
| **Precio** | ¿Es gratuito o tiene licencia? |
| **Integración** | ¿Se conecta directamente a la base de datos? |

---

## Frases Clave del Instructor

> *"No se bajen en algún lugar y les asignen un proyecto sin pedir el diagrama entidad-relación."*

> *"Si tienen un diagrama súper enredado, vayan viendo las tablas que tienen menos relaciones entre sí o las tablas más pequeñas."*

> *"No traten de asimilar todo en completo porque les va a levantar la cabeza, se van a estresar."*

> *"Ustedes van a saber qué queries son posibles de hacer, qué cosas pueden solicitar, qué cosas no son posibles de extraer."*

> *"Espero que se diviertan, se relajen y ya van a ver qué divertido es empezar a trabajar y mostrar nuestro diseño de base de datos."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **DER** | Diagrama Entidad-Relación (representación visual de la BD) |
| **Propósito** | Entender estructura, planificar queries, documentar |
| **Cómo abordar** | Identificar tablas principales → tablas pequeñas → relaciones |
| **Herramientas** | draw.io, dbdiagram.io, DBeaver, pgAdmin, TablePlus |
| **Proyecto** | Diseñar base de datos para clon de Medium |
| **Próximo paso** | Crear el diagrama paso a paso con la herramienta elegida |

---

> **Tip Final del DBA Senior:**
>
> El diagrama entidad-relación es el **plano arquitectónico** de tu base de datos. No construirías una casa sin planos, no construyas una base de datos sin DER.
>
> **Mi flujo de trabajo para nuevos proyectos:**
>
> 1. **Papel o pizarra** → Boceto inicial de entidades principales
> 2. **Herramienta digital** → dbdiagram.io o draw.io
> 3. **Refinar relaciones** → Definir 1:1, 1:N, N:N
> 4. **Exportar SQL** → Generar script de creación
> 5. **Versionar** → Guardar diagrama y script en Git
>
> **Consejo para entrevistar candidatos:** Pedir que diseñen un diagrama entidad-relación para un sistema pequeño (ej. biblioteca, red social) es una excelente prueba de capacidad de diseño y pensamiento lógico.
>
> **Próxima clase:** Comenzaremos a diseñar nuestro DER para Medium usando una herramienta práctica, creando las primeras entidades y relaciones.