# Buenas Prácticas, Recomendaciones y Análisis de Bases de Datos Existentes

**Objetivos:**

- Aprender a analizar bases de datos existentes sin prejuicios
- Comprender que todo diseño de base de datos resuelve una necesidad específica
- Diferenciar entre reglas (obligatorias) y recomendaciones (consejos basados en experiencia)
- Identificar buenas prácticas para el diseño de bases de datos
- Desarrollar una mentalidad constructiva al evaluar diseños ajenos

---

## La Mentalidad Correcta al Analizar una Base de Datos

### El error más común

> *"No lleguen con el machete desenvainado a volar cabezas. No digan 'eso no sirve', 'eso es basura', 'vos tenés...' No lleguen con esa mentalidad."*

| Mentalidad destructiva | Mentalidad constructiva |
|----------------------|------------------------|
| "Esto está mal" | "¿Por qué se tomó esta decisión?" |
| "Yo lo haría diferente" | "¿Qué necesidad resolvía este diseño?" |
| "Esto es obsoleto" | "¿Qué puedo aprender de esta solución?" |
| "Quien hizo esto no sabía" | "Hay cosas buenas que podemos tomar" |

### La verdad fundamental

> *"Si es una base de datos que viene de muchos años, significa que esa base de datos resolvió una necesidad. Y la necesidad es lo que dio vida a la base de datos."*

| Implicación | Explicación |
|-------------|-------------|
| **El diseño sirvió** | Cumplió su propósito en su contexto |
| **Hay cosas buenas** | Se pueden tomar lecciones positivas |
| **Se puede mejorar** | Expandir, añadir constraints, optimizar queries |
| **No empezar de cero** | Trabajar con lo existente, no contra ello |

---

## Reglas vs Recomendaciones

### Diferencia fundamental

| Tipo | Característica | Ejemplo |
|------|----------------|---------|
| **Reglas** | Obligatorias, universales | Toda tabla debe tener una PK |
| **Recomendaciones** | Consejos basados en experiencia | Usar snake_case para nombres |

### Reglas básicas (no negociables)

| Regla | ¿Por qué? |
|-------|-----------|
| Toda tabla debe tener una llave primaria | Identificar registros de forma única |
| Los tipos de datos deben ser adecuados | Integridad de datos |
| Las FK deben tener el mismo tipo que la PK referenciada | Integridad referencial |
| Los nombres deben ser consistentes | Mantenibilidad |
| Documentar decisiones importantes | Comprensión por otros desarrolladores |

### Recomendaciones (consejos útiles pero no obligatorios)

| Recomendación | ¿Por qué es útil? |
|---------------|------------------|
| Usar snake_case en lugar de espacios | Evita problemas de sintaxis |
| Preferir `IDENTITY` sobre `SERIAL` en proyectos nuevos | Estándar SQL, más control |
| No crear índices "por si acaso" | Evita consumo innecesario de espacio |
| Usar `TIMESTAMPTZ` para fechas | Manejo correcto de husos horarios |
| Mantener nombres en inglés | Consistencia con código y APIs |

> *"Las reglas se deben de seguir. Las recomendaciones son consejos, basados en experiencia, para que no pasen por los mismos problemas que otras personas pasaron."*

---

## Cómo Analizar una Base de Datos Existente

### Proceso recomendado

| Paso | Acción | Pregunta guía |
|------|--------|---------------|
| 1 | Identificar la entidad principal | ¿Cuál es el propósito central del sistema? |
| 2 | Mapear relaciones principales | ¿Cómo se conectan las tablas más importantes? |
| 3 | Entender decisiones cuestionables | ¿Por qué alguien decidió unir estas tablas? |
| 4 | Evaluar normalización | ¿Hay redundancia? ¿Es intencional? |
| 5 | Proponer mejoras | ¿Qué se puede optimizar sin romper funcionalidad? |

### Lo que puedes aprender

> *"Ver cómo lo hubieran expandido, tal vez cómo hubieras separado estas tablas, por qué esta persona decidió unir las tablas, cómo se manejan los usuarios, las habitaciones..."*

| Observación | Posible razón |
|-------------|---------------|
| Tablas desnormalizadas | Rendimiento (evitar JOINs) |
| Nombres inconsistentes | Evolución del sistema en el tiempo |
| Falta de FK explícitas | Decisiones de rendimiento o migración |
| Columnas redundantes | Evitar consultas complejas |

---

## Fuentes de Buenas Prácticas

### Inspiración del instructor

> *"Buenas prácticas, recomendaciones que tomé de Microsoft, GitHub y de mi propia experiencia profesional trabajando con bases de datos bastante grandes (millones de registros) en una institución gubernamental."*

| Fuente | Aporta |
|--------|--------|
| **Microsoft** | Estándares empresariales, documentación técnica |
| **GitHub** | Prácticas de código abierto, ejemplos reales |
| **Experiencia personal** | Lecciones aprendidas en producción |

---

## Recomendaciones Clave (Resumen)

| Área | Recomendación | ¿Por qué? |
|------|---------------|-----------|
| **Nombres** | Usar snake_case, en inglés | Consistencia, evitar caracteres especiales |
| **PK** | Preferir `IDENTITY` o `UUID` | Control, estándares modernos |
| **Fechas** | Usar `TIMESTAMPTZ` | Manejo correcto de zonas horarias |
| **Índices** | Crear basados en consultas reales | Evitar desperdicio |
| **FK** | Siempre con mismo tipo que PK | Integridad referencial |
| **NULL** | Evitar NULLs cuando sea posible | Simplificar consultas |
| **Documentación** | Mantener DER actualizado | Facilitar onboarding |
| **Versionado** | Scripts SQL en Git | Control de cambios |

---

## Lo Que Viene en la Sección

| Actividad | Descripción |
|-----------|-------------|
| **Continuar diseño** | Seguir trabajando en nuestra base de datos |
| **Tareas y ejercicios** | Aplicar lo aprendido |
| **Análisis de BD existente** | Evaluar una base de datos previamente creada |
| **Ejercicio Airbnb** | Analizar diseño de habitaciones, usuarios, reservas |
| **Presentaciones** | Buenas prácticas, recomendaciones (10 min) |

> *"Dos presentaciones de diez minutos (disculpen si me tomo agua o café). Están llenas de buenas prácticas, recomendaciones que tomé de Microsoft, GitHub y de mi propia experiencia."*

---

## Frases Clave del Instructor

> *"No lleguen con el machete desenvainado a volar cabezas. No digan 'eso no sirve', 'eso es basura'."*

> *"Si es una base de datos que viene de muchos años, significa que esa base de datos resolvió una necesidad."*

> *"Las reglas se deben de seguir. Las recomendaciones son consejos para que no pasen por los mismos problemas que otras personas pasaron."*

> *"Cada quien diseña la base de datos como mejor se adapte. Ustedes son quienes van a darle mantenimiento."*

> *"Puede que todo esté bueno y solo ocupemos expandirlo, añadir constraints, pulirlo u optimizar queries."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Mentalidad clave** | Analizar sin prejuicios, entender el contexto |
| **Reglas** | Obligatorias (ej. toda tabla debe tener PK) |
| **Recomendaciones** | Consejos basados en experiencia |
| **Fuentes** | Microsoft, GitHub, experiencia personal |
| **Ejercicio principal** | Análisis de base de datos de Airbnb |
| **Próximo paso** | Presentaciones de buenas prácticas |

---

> **Tip Final del DBA Senior:**
>
> La lección más importante de esta sección no es técnica, es **humana**.
>
> He visto desarrolladores juniors llegar a equipos establecidos y decir: "Esta base de datos está mal diseñada, hay que rehacerla desde cero". Eso es un error catastrófico.
>
> **Lo que no saben:**
> - Por qué se tomaron esas decisiones (rendimiento, tiempo, recursos)
> - Qué sistemas dependen de esa estructura
> - Qué datos históricos tienen 10 años de antigüedad
> - Cuánto costaría migrar (en tiempo, dinero, riesgos)
>
> **Enfoque correcto:**
> 1. **Preguntar primero** → "¿Por qué está así?"
> 2. **Entender el contexto** → "¿Qué necesidad resolvía?"
> 3. **Proponer gradualmente** → "¿Podríamos mejorar X sin romper Y?"
> 4. **Respetar la historia** → "Hay lecciones que aprender aquí"
>
> **Próxima clase:** Ejercicio práctico con base de datos de Airbnb. Analizaremos un diseño real, identificaremos aciertos y áreas de mejora, y aplicaremos las recomendaciones de la sección.