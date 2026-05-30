# Buenas Prácticas y Recomendaciones para el Diseño de Bases de Datos

**Objetivos:**

- Comprender los objetivos fundamentales de un buen diseño de bases de datos
- Aplicar principios prácticos para minimizar redundancia y proteger la precisión
- Adoptar estándares de nomenclatura y documentación
- Evitar deuda técnica y pensar en el largo plazo
- Priorizar la seguridad y privacidad de los datos

---

## El Punto de Partida: Definir el Objetivo

### Dos preguntas fundamentales

> *"Antes de comenzar cualquier diseño, es importante responder: ¿cuál es el objetivo de nuestra base de datos? y ¿cómo vamos a usar esa base de datos?"*

| Pregunta | Implicación |
|----------|-------------|
| **¿Para qué?** | Define el dominio del problema (hospital, e-commerce, red social) |
| **¿Cómo se usará?** | Define patrones de acceso, consultas frecuentes, volumen de datos |

### El diseño debe "gritar" su propósito

> *"Nuestro diseño de base de datos debería de gritar cuál es el objetivo que estamos creando."*

| Si es para un hospital... | Debe tener tablas como: |
|--------------------------|------------------------|
| Pacientes | `patients` |
| Médicos | `doctors` |
| Medicamentos | `medications` |
| Citas | `appointments` |

> *"Si al ver la base de datos no saben si es para un dealership, real estate o un hospital, hay problemas."*

---

## Los Cuatro Objetivos de un Buen Diseño

| Objetivo | Descripción |
|----------|-------------|
| **Minimizar la redundancia** | Evitar datos duplicados (normalización) |
| **Proteger la precisión** | No permitir basura (constraints, checks, FKs) |
| **Ser accesible** | Alta disponibilidad, consultas eficientes |
| **Cumplir expectativas** | Resolver la necesidad para la que fue creada |

### Sobre la precisión (Ley de Murphy)

> *"Si dejamos una puerta abierta para que alguien meta basura, va a meter basura. Si hay una mínima posibilidad de que suceda, va a suceder en algún punto en el tiempo."*

**Aplicación:** Usa constraints, checks, NOT NULL, FKs. No confíes en que la aplicación validará todo.

---

## Recomendaciones Clave

### 1. Investigar diseños similares

> *"Pueden aprender mucho de los errores de otras personas. Inviertan 30 minutos en investigar, van a sacar cosas muy productivas."*

| Dónde buscar | Qué buscar |
|--------------|------------|
| GitHub | Esquemas de proyectos open source |
| Stack Overflow | Discusiones sobre diseños |
| Documentación oficial | Casos de uso comunes |

### 2. Involucrar a los stakeholders

> *"Traigan a las partes involucradas cuando se haga la idea inicial del diseño. Esto nos dará insights, palabras clave o terminologías importantes."*

| Beneficio | Explicación |
|-----------|-------------|
| **Terminología correcta** | Usar los mismos nombres que el negocio |
| **Requerimientos reales** | Lo que realmente necesitan, no lo que suponemos |
| **Alineamiento** | El diseño refleja las necesidades del negocio |

### 3. Mantener todo lo más simple posible (KISS)

> *"No sobrecomplicar las cosas. No poner supernombres enredados en las tablas. Mantener los índices sencillos."*

| Evitar | Preferir |
|--------|----------|
| Tablas con 100+ columnas | Dividir en tablas relacionadas |
| Nombres crípticos | Nombres descriptivos (ej. `usr_accnt_hst` → `user_account_history`) |
| Índices excesivos | Índices basados en consultas reales |

### 4. Usar estandarización

> *"Si vienen de una base de datos heredada que va a seguir creciendo, mantengan las mismas estandarización: mismos nombres de tablas, índices, relaciones."*

| Mantener consistente | Ejemplo |
|---------------------|---------|
| Convención de nombres | `snake_case` en todas las tablas |
| Tipo de PK | Todo `BIGINT` o todo `UUID`, no mezclar |
| Sufijos/Fijos | `created_at`, `updated_at` en todas las tablas |

### 5. Pensar en modificaciones futuras

> *"Las bases de datos van a ir creciendo, evolucionando. Tenemos que estar conscientes de que eso va a suceder."*

| Consideración | Acción |
|---------------|--------|
| Nuevas columnas | Usar `NULL` por defecto (menos disruptivo) |
| Cambios de tipo | Planear migraciones, no cambios directos |
| Volumen de datos | Diseñar para crecimiento (índices, particionamiento) |

### 6. Mantener la deuda técnica baja

> *"Deuda técnica es cuando haces algo que sabes que está mal o que tendrías que mejorarlo. Si acumulas deuda técnica, luego se vuelve impagable."*

| Ejemplo de deuda técnica | Mejor solución |
|-------------------------|----------------|
| Guardar emails como `VARCHAR(255)` sin validación | Agregar `CHECK (email ~ '^[^@]+@[^@]+$')` |
| No crear FK por "ahorrar tiempo" | Crear FK desde el inicio |
| Usar tipo de dato incorrecto | Usar el tipo adecuado (ej. `DATE` no `VARCHAR`) |

### 7. Normalizar, pero con balance

> *"El objetivo de la normalización es evitar redundancia de datos y que nuestras tablas no tengan tantos nulos."*

| Situación | Recomendación |
|-----------|---------------|
| Muchos NULLs en una columna | Considerar tabla separada (relación 1:1) |
| Datos repetidos | Crear tabla de referencia (ej. `countries`) |
| Rendimiento crítico | Desnormalización controlada puede ser aceptable |

### 8. Pensar en largo plazo

> *"La base de datos va a vivir más que las aplicaciones que dependen de ella."*

| La aplicación puede morir... | La base de datos sigue |
|------------------------------|----------------------|
| Cambios de framework | Los datos permanecen |
| Reescritura completa | El esquema puede perdurar |
| Cierre del proyecto | Los datos son activo de la empresa |

### 9. Crear documentación y diagrama DER

> *"Crear la documentación y el diagrama es indispensable. Es parte de la documentación técnica que tienen que dar."*

| Qué documentar | Formato |
|----------------|---------|
| Diagrama entidad-relación | Visual (PDF, imagen) |
| Descripción de tablas | Texto en repositorio |
| Decisiones de diseño | Wiki o markdown |
| Cambios importantes | Migraciones comentadas |

### 10. Probar el diseño

> *"Asegurarse de que van a poder consultar la información que están esperando, como lo están esperando."*

| Prueba | Qué verificar |
|--------|---------------|
| Consultas esperadas | ¿Funcionan con el diseño actual? |
| Consultas de reporte | ¿Son eficientes? |
| Casos borde | ¿Qué pasa si hay NULLs? |

### 11. Evitar abreviaturas (con excepciones)

> *"Tratar de evitar abreviaturas hasta donde sea posible. Hay excepciones como i18n (internacionalización) o PK/FK."*

| ❌ Evitar | ✅ Preferir |
|----------|-------------|
| `cust_id` | `customer_id` |
| `trans_amt` | `transaction_amount` |
| `ord_dt` | `order_date` |

**Excepciones aceptables:**
- `id` (identificador)
- `pk` / `fk` (en nombres de constraints)
- `i18n` (internacionalización, estándar)
- `url` (ubicación de recurso)

### 12. No reinventar la rueda

> *"Si ya tienen una forma de generar secuencias, números autoincrementados o funciones, úsenlas. No creen lo que ya existe."*

| No reinventes | Usa lo que ofrece PostgreSQL |
|---------------|------------------------------|
| Auto-incremento | `IDENTITY` o `SERIAL` |
| Validación de email | `CHECK (email ~ '^...$')` |
| Búsqueda de texto | `tsvector` / `tsquery` |

### 13. Usar lo que el motor ofrece

> *"Si quieren encriptar contraseñas, pueden usar el motor de base de datos para hacerlo. Muchas veces es más fácil hacer una modificación en la base de datos que modificar aplicativos en producción."*

| Funcionalidad | Extensión/función de PostgreSQL |
|---------------|--------------------------------|
| Encriptación | `pgcrypto` (`encrypt()`, `decrypt()`) |
| UUID | `gen_random_uuid()` |
| Búsqueda de texto completo | `tsvector`, `tsquery` |
| JSON | Tipo `JSONB` + operadores |

### 14. Aplicar constraints (checks, llaves, índices)

> *"Hagan todo lo que puedan para evitar que basura entre en su base de datos. Dedicar un par de momentos en el diseño va a pagar muy bien a la larga."*

| Constraint | Propósito |
|------------|-----------|
| `NOT NULL` | Evitar valores vacíos |
| `CHECK` | Validar rangos, formatos |
| `UNIQUE` | Evitar duplicados |
| `FOREIGN KEY` | Integridad referencial |
| `PRIMARY KEY` | Identificador único |

### 15. Priorizar la privacidad de los datos

> *"No graben información sensible si no está encriptada. No graben contraseñas si no están hasheadas (hash de una sola vía). Las contraseñas deben ser hasheadas."*

| Dato sensible | Cómo protegerlo |
|---------------|-----------------|
| Contraseñas | Hash + salt (bcrypt, argon2) |
| Números de tarjeta | Encriptación (o no guardarlos) |
| Datos personales | Encriptación, columnas restringidas |
| Información médica | Cumplir normativas (HIPAA, etc.) |

### 16. Tratar los datos como el activo más valioso

> *"Las aplicaciones pueden reventar, los servidores pueden caerse, todo puede irse al demonio, pero la base de datos es lo más importante para la empresa. Ahí está la información de los clientes."*

| Prioridad | Acción |
|-----------|--------|
| Backups | Respaldos regulares, probar restauración |
| Seguridad | Usuarios con mínimos privilegios |
| Monitoreo | Detectar anomalías, acceso no autorizado |
| Cumplimiento | GDPR, CCPA, normativas aplicables |

### 17. Nombres: minúsculas, sin espacios, snake_case

> *"Es realmente un martirio tener que poner comillas para hacer referencia a tablas con espacios o mayúsculas."*

| ❌ Evitar | ✅ Usar |
|----------|---------|
| `User Orders` | `user_orders` |
| `userName` | `user_name` |
| `FechaCreacion` | `created_at` |
| `Clientes` (español) | `customers` (inglés) |

**Razones:**
- PostgreSQL es case-sensitive con comillas
- Sin comillas, todo se convierte a minúsculas
- Espacios requieren comillas dobles (tedioso)
- Inglés mantiene consistencia con código

---

## Resumen Rápido de la Sesión

| Área | Recomendación clave |
|------|---------------------|
| **Objetivo** | Definirlo antes de diseñar |
| **Simplicidad** | KISS: mantener simple |
| **Consistencia** | Estándares en toda la BD |
| **Normalización** | Evitar redundancia, minimizar NULLs |
| **Deuda técnica** | Mantener baja, pagar rápido |
| **Documentación** | DER actualizado obligatorio |
| **Seguridad** | Datos sensibles encriptados |
| **Nombres** | snake_case, minúsculas, sin espacios |
| **Constraints** | Usarlos para evitar basura |

---

> **Tip Final del DBA Senior:**
>
> De todas las recomendaciones, hay tres que considero **no negociables** en cualquier proyecto profesional:
>
> **1. Siempre usar snake_case sin espacios**
> ```sql
> -- ✅ Correcto
> CREATE TABLE user_orders (order_id BIGINT, created_at TIMESTAMPTZ);
> 
> -- ❌ Problemas garantizados
> CREATE TABLE "User Orders" ("order id" BIGINT, "created at" TIMESTAMPTZ);
> ```
>
> **2. Siempre tener constraints de integridad**
> ```sql
> -- No confiar en que la aplicación valide
> ALTER TABLE orders ADD CHECK (amount >= 0);
> ALTER TABLE users ALTER COLUMN email SET NOT NULL;
> ```
>
> **3. Siempre documentar (mínimo: DER)**
> - El DER no es opcional
> - El equipo debe poder ver la estructura de un vistazo
> - Incluir en el repositorio del proyecto
>
> **Próxima clase:** Continuación de buenas prácticas y ejemplos prácticos de aplicación.