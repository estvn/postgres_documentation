# Inicio de la Sección 3 — Fundamentos de Consultas SQL

**Objetivos:**

- Comprender la estructura y los objetivos de la Sección 3 del curso
- Identificar las operaciones CRUD básicas (Crear, Leer, Actualizar, Eliminar)
- Reconocer la portabilidad del conocimiento SQL entre diferentes motores de bases de datos
- Establecer expectativas realistas sobre la progresión de dificultad
- Prepararse para la metodología de aprendizaje basada en tareas prácticas

---

## Estructura de la Sección 3

| Enfoque | Descripción |
|---------|-------------|
| **Tema principal** | Operaciones fundamentales con tablas relacionales |
| **Operaciones cubiertas** | Inserciones, actualizaciones, eliminaciones, selecciones (SELECT, INSERT, UPDATE, DELETE) |
| **Metodología** | Aprendizaje basado en tareas prácticas |
| **Nivel de partida** | Cero absoluto (sin conocimientos previos) |
| **Progresión** | Desde lo más básico hasta ejercicios complejos |

---

## Operaciones CRUD en SQL

| Operación | Comando SQL | Descripción |
|-----------|-------------|-------------|
| **Crear** | `INSERT` | Agregar nuevos registros a una tabla |
| **Leer** | `SELECT` | Consultar y extraer datos de la base de datos |
| **Actualizar** | `UPDATE` | Modificar registros existentes |
| **Eliminar** | `DELETE` | Remover registros de una tabla |

> **Tip PostgreSQL (DBA Senior):** Estas cuatro operaciones son el 90% del trabajo diario de cualquier persona que trabaje con bases de datos — desarrolladores, analistas, DBAs. Dominar el CRUD es como aprender las reglas básicas de la gramática antes de escribir una novela.

---

## Curva de Aprendizaje Esperada

```
Complejidad
    ▲
    │                              ┌────────────────┐
    │                              │  Ejercicio     │
    │                              │  final: dividir│
    │                         ┌────┘  columnas      │
    │                    ┌────┘                    │
    │               ┌────┘                         │
    │          ┌────┘                              │
    │     ┌────┘                                   │
    │ ┌───┘                                        │
    │ │ (Comienza muy lento)                       │
    └─┴─────────────────────────────────────────────► Tiempo
         Primeros     Ejercicios    Ejercicio
         ejercicios   intermedios   complejo
```

**Frase clave del instructor:**

> *"Sin darse cuenta, van a ser el último ejercicio que es básicamente basado en una columna, poder cortarla específicamente en el punto que usted necesita y crearla y separarla en dos columnas."*

---

## Portabilidad del Conocimiento SQL

### ¿Qué es portabilidad?

El conocimiento adquirido en este curso se aplica a **cualquier base de datos relacional** con mínimas diferencias sintácticas.

### Matriz de compatibilidad

| Operación | PostgreSQL | MySQL | SQL Server | Oracle |
|-----------|------------|-------|------------|--------|
| `SELECT` | ✅ | ✅ | ✅ | ✅ |
| `INSERT` | ✅ | ✅ | ✅ | ✅ |
| `UPDATE` | ✅ | ✅ | ✅ | ✅ |
| `DELETE` | ✅ | ✅ | ✅ | ✅ |
| `LIKE` con `%` | ✅ | ✅ | ✅ | ✅ (diferente comodín para algunos casos) |
| Concatenación | `\|\|` | `CONCAT()` o `\|\|` | `+` o `CONCAT()` | `\|\|` |

> **Nota sobre diferencias:**
> - **Concatenación:** PostgreSQL usa `||`; SQL Server prefiere `+`
> - **Límite de filas:** PostgreSQL usa `LIMIT`; SQL Server usa `TOP`; Oracle usa `ROWNUM`
> - **Funciones de fecha:** Varían significativamente entre motores

> **Tip PostgreSQL (DBA Senior):** Aunque SQL es estándar ANSI, cada motor tiene sus "dialectos". En mi experiencia migrando bases de datos, las diferencias más problemáticas no son en queries simples, sino en:
> - Funciones de fecha/hora
> - Comportamiento de transacciones
> - Funciones de ventana (window functions)
> - Manejo de valores NULL
> 
> Para este curso, nos enfocamos en el estándar que funciona en todas partes.

---

## Ejercicio Final de la Sección (Vista Preliminar)

| Habilidad | Descripción |
|-----------|-------------|
| **Manipulación de strings** | Cortar una columna en puntos específicos |
| **Creación de columnas** | Generar nuevas columnas a partir de datos existentes |
| **Separación de información** | Dividir datos combinados en componentes individuales |
| **Aplicación práctica** | Representar la información esperada con precisión |

**Ejemplo conceptual de lo que aprenderán:**

```sql
-- Situación inicial: columna con datos combinados
'Fernando Rela' → 'Ingeniero de Datos'

-- Lo que podrán hacer al final:
-- Separar nombre completo en nombre y apellido
-- Extraer substrings basados en posiciones específicas
-- Crear nuevas columnas con información procesada
```

---

## Metodología de Trabajo

### ¿Cómo serán las clases?

| Elemento | Descripción |
|----------|-------------|
| **Explicación** | El instructor presenta un concepto |
| **Demostración** | Ejemplo práctico en PostgreSQL |
| **Tarea** | Se les pide resolver un problema similar |
| **Solución** | El instructor muestra la resolución |

> **Recomendación del instructor:** Pausen el video, intenten resolver la tarea por su cuenta, luego continúen para verificar.

### ¿Por qué tantas tareas?

> *"Está lleno de tareas y varias tareas en los cuales yo le voy a decir ustedes, '¿ok? Esto es lo que ustedes tienen que hacer'."*

| Beneficio | Explicación |
|-----------|-------------|
| **Afianzamiento** | La práctica activa consolida el aprendizaje |
| **Detección de errores** | Aprender tanto de aciertos como de equivocaciones |
| **Confianza** | Desarrollar seguridad al escribir consultas |
| **Automatización** | Convertir conceptos en habilidades automáticas |

---

## Temario Detallado de la Sección 3

| Orden | Tema | Complejidad |
|-------|------|-------------|
| 1 | `SELECT` básico y filtros simples | Muy baja |
| 2 | `INSERT` para agregar datos | Muy baja |
| 3 | `UPDATE` para modificar registros | Baja |
| 4 | `DELETE` para eliminar datos | Baja |
| 5 | Filtros avanzados con `WHERE` | Media |
| 6 | Ordenamiento con `ORDER BY` | Media |
| 7 | Operadores `LIKE`, `IN`, `BETWEEN` | Media |
| 8 | Funciones de strings básicas | Media-Alta |
| 9 | **Ejercicio integrador:** División de columnas | Alta |

---

## Expectativas Realistas

| No esperen... | Pero sí esperen... |
|---------------|---------------------|
| Escribir queries complejos el primer día | Empezar muy lento, paso a paso |
| Memoria perfecta de toda la sintaxis | Usar la hoja de atajos y documentación |
| Resultados perfectos sin errores | Cometer errores y aprender de ellos |
| Terminar en 2 horas | Una progresión gradual pero constante |

**Recordatorio del instructor:**

> *"Yo sé que muchas personas van a sentir esto que empiezan muy lento, pero poco a poco ustedes van a ir viendo cómo vamos creciendo en complejidad."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Sección** | 3 del curso |
| **Temas principales** | SELECT, INSERT, UPDATE, DELETE |
| **Metodología** | Aprendizaje basado en tareas prácticas |
| **Nivel de inicio** | Cero absoluto |
| **Progresión** | Muy lenta al principio → creciente en complejidad |
| **Ejercicio final** | División de columnas (strings avanzados) |
| **Portabilidad** | 80-90% aplicable a otros motores SQL |
| **Próximo paso** | Comenzar con operaciones básicas |

---

> **Tip PostgreSQL (DBA Senior):** La sección 3 es el cimiento de todo lo demás. En mis 10+ años trabajando con bases de datos, he visto desarrolladores junior con dificultades porque no dominaban bien estas operaciones básicas. **Tómense su tiempo con esta sección.** Practiquen cada tarea aunque sea repetitiva. El dominio del CRUD es lo que distingue a alguien que "sabe SQL" de alguien que realmente **entiende** cómo trabajar con datos relacionales.

> **Advertencia motivacional:** Van a equivocarse. Van a escribir `SELCT` en lugar de `SELECT` (me sigue pasando después de una década). Van a olvidar el `WHERE` en un `DELETE` y van a borrar todo (por eso siempre comenzamos con transacciones en producción). Cada error es una lección que no olvidarán. Persistan.