# Llaves en Bases de Datos — Primary, Foreign, Composite, Candidate y Super Key

**Objetivos:**

- Comprender la importancia de las llaves para la integridad referencial
- Diferenciar entre los tipos de llaves: Primary, Foreign, Composite, Candidate y Super Key
- Identificar por qué una llave primaria debe ser controlada por el sistema (no depender de terceros)
- Entender el concepto de integridad referencial
- Aprender las reglas de tipo de dato entre llaves primarias y foráneas

---

## Integridad Referencial: El Propósito de las Llaves

### ¿Qué pasaría sin llaves?

> *"Si no tuvieran estas llaves o integridad referencial, pueden tener órdenes huérfanas que no sabemos a quién pertenecen."*

| Sin integridad referencial | Con integridad referencial |
|---------------------------|---------------------------|
| Órdenes sin cliente asociado | Cada orden tiene un cliente válido |
| Datos inconsistentes | Datos que "cruzan" correctamente |
| No se puede confiar en los reportes | Los reportes son precisos |
| El desarrollador debe validar manualmente | La base de datos garantiza la relación |

### ¿Se puede trabajar sin llaves?

> *"Técnicamente pueden trabajar sin llaves mediante queries y simular relaciones, pero perderíamos mucho poder de la base de datos referencial y nadie nos garantizaría la integridad referencial."*

**Recomendación del instructor:** Siempre usar llaves. Es una buena práctica.

---

## Tipos de Llaves (Keys)

### Resumen general

| Tipo de llave | Propósito principal | ¿Obligatoria? |
|---------------|--------------------|----------------|
| **Primary Key (PK)** | Identifica cada fila de forma única | ✅ Sí (99.9% de los casos) |
| **Foreign Key (FK)** | Establece relación entre tablas | Depende del diseño |
| **Composite Key** | Llave primaria con múltiples columnas | Cuando se necesita |
| **Candidate Key** | Alternativas posibles para PK | Opcional |
| **Super Key** | Conjunto que identifica únicamente | Teórico (diseño) |

---

## Primary Key (Llave Primaria)

### Definición

> *"La llave primaria identifica el registro de forma única. Una tabla puede tener varios identificadores únicos, pero solo una llave primaria."*

### Características

| Característica | Explicación |
|----------------|-------------|
| **Unicidad** | No puede haber dos filas con el mismo valor |
| **No nulo (NOT NULL)** | Toda fila debe tener un valor |
| **Inmutable** | Idealmente no debería cambiar nunca |
| **Una por tabla** | Solo una llave primaria por tabla |

### Ejemplo del mundo real

```sql
-- La tabla EMPLOYEES tiene múltiples identificadores únicos
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,  -- ← PK (controlada por el sistema)
    passport_number VARCHAR(20) UNIQUE,  -- ← Candidate key
    license_number VARCHAR(20) UNIQUE,   -- ← Candidate key
    sin_number VARCHAR(20) UNIQUE,       -- ← Candidate key
    email VARCHAR(100) UNIQUE,           -- ← Candidate key
    first_name VARCHAR(50),
    last_name VARCHAR(50)
);
```

### ¿Cuál elegir como PK?

| Identificador | ¿Usar como PK? | Razón |
|---------------|----------------|-------|
| `employee_id` (generado por sistema) | ✅ Sí | Controlado por nosotros |
| `passport_number` (gobierno) | ❌ No | Depende de terceros |
| `email` | ❌ No | Puede cambiar |
| `sin_number` | ❌ No | Depende de terceros, puede cambiar |

### Consejo del instructor

> *"Traten de no depender de terceros para su llave primaria. Es mejor tener un ID independiente y controlado por nosotros. Si la llave de terceros cambia, bajo condiciones fuera de nuestro control, puede impactar muy abruptamente nuestra base de datos."*

---

## Foreign Key (Llave Foránea)

### Definición

> *"Después de la llave primaria, la llave foránea es la más común. Apunta a la llave primaria de otra tabla."*

### Ejemplo

```sql
-- Tabla de departamentos
CREATE TABLE departments (
    dept_id SERIAL PRIMARY KEY,
    dept_name VARCHAR(100)
);

-- Tabla de empleados con FK a departments
CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    emp_name VARCHAR(100),
    dept_id INTEGER REFERENCES departments(dept_id)  -- ← Foreign Key
);
```

### Representación visual

```
┌──────────────────┐         ┌──────────────────┐
│   departments    │         │    employees     │
├──────────────────┤         ├──────────────────┤
│ dept_id (PK) ────┼────────┼─ dept_id (FK)    │
│ dept_name        │         │ emp_id (PK)      │
└──────────────────┘         │ emp_name         │
                             └──────────────────┘
```

### Regla fundamental: Mismo tipo de dato

> *"El campo FK debe tener exactamente las mismas restricciones y tipo de dato que la PK a la que referencia."*

| Tipo de PK | Tipo requerido en FK |
|------------|---------------------|
| `INTEGER` | `INTEGER` |
| `SERIAL` | `INTEGER` |
| `VARCHAR(20)` | `VARCHAR(20)` |
| `UUID` | `UUID` |

### Contradicción

```sql
-- ❌ Incorrecto: tipos incompatibles
CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    dept_id VARCHAR(10) REFERENCES departments(dept_id)  -- ¡dept_id es INTEGER!
);

-- ✅ Correcto: mismos tipos
CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    dept_id INTEGER REFERENCES departments(dept_id)  -- INTEGER como dept_id
);
```

---

## Composite Key (Llave Compuesta)

### Definición

> *"Cuando una llave primaria consta de dos o más atributos, se conoce como llave compuesta."*

### Ejemplo

```sql
-- Un empleado puede trabajar en múltiples proyectos con diferentes roles
-- La combinación (emp_id, project_id, role_id) identifica de forma única
CREATE TABLE employee_assignments (
    emp_id INTEGER REFERENCES employees(emp_id),
    project_id INTEGER REFERENCES projects(project_id),
    role_id INTEGER REFERENCES roles(role_id),
    assigned_date DATE,
    PRIMARY KEY (emp_id, project_id, role_id)  -- ← Composite PK
);
```

### ¿Cuándo usar composite key?

| Escenario | Ejemplo |
|-----------|---------|
| Tabla intermedia (N:N) | students ↔ classes → (student_id, class_id) |
| Asignaciones con roles | empleado + proyecto + rol |
| Historial con tiempo | (usuario_id, fecha_inicio) |

---

## Candidate Key (Clave Candidata)

### Definición

> *"Un atributo o conjunto de atributos que identifica de forma única un registro. Todos los candidatos a llave primaria que NO fueron elegidos son Candidate Keys."*

### Ejemplo

```sql
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,      -- ← Esta es la PK
    passport_number VARCHAR(20) UNIQUE,  -- ← Candidate key
    license_number VARCHAR(20) UNIQUE,   -- ← Candidate key
    sin_number VARCHAR(20) UNIQUE,       -- ← Candidate key
    email VARCHAR(100) UNIQUE            -- ← Candidate key
);
```

### Candidate Keys en este ejemplo

| Columna | ¿Es Candidate Key? | ¿Por qué? |
|---------|-------------------|-----------|
| `employee_id` | Sí (pero es la PK elegida) | Único por diseño |
| `passport_number` | Sí | Único (dato real) |
| `license_number` | Sí | Único (dato real) |
| `sin_number` | Sí | Único (dato real) |
| `email` | Sí | Debe ser único por requisito |
| `first_name` | No | Puede haber personas con el mismo nombre |

---

## Super Key

### Definición

> *"Un conjunto de atributos que puede identificar de forma única un registro. Usualmente es un superconjunto de una Candidate Key."*

### Ejemplo

```sql
-- Sabemos que employee_id es único
-- Por lo tanto, cualquier combinación QUE CONTENGA employee_id también es única
```

| Super Key | ¿Es única? | Explicación |
|-----------|-----------|-------------|
| `employee_id` | ✅ Sí | La PK misma |
| `employee_id + first_name` | ✅ Sí | Contiene employee_id |
| `employee_id + last_name + email` | ✅ Sí | Contiene employee_id |
| `passport_number` | ✅ Sí | Candidate key |
| `passport_number + first_name` | ✅ Sí | Contiene candidate key |
| `first_name + last_name` | ❌ No | Puede haber duplicados |

### Relevancia práctica

El concepto de Super Key es más teórico que práctico para la mayoría de los desarrolladores. Es útil en diseño formal de bases de datos (normalización).

---

## Resumen de Tipos de Llaves

| Tipo | Se define en SQL | ¿Única? | ¿NOT NULL? | Propósito |
|------|-----------------|---------|-----------|-----------|
| **Primary Key** | `PRIMARY KEY` | Sí | Sí | Identificar cada fila |
| **Foreign Key** | `REFERENCES` | No necesariamente | No necesariamente | Relacionar tablas |
| **Composite Key** | `PRIMARY KEY (col1, col2)` | Sí (combinación) | Sí | Múltiples atributos como PK |
| **Candidate Key** | `UNIQUE` | Sí | Depende | Alternativa para PK |
| **Super Key** | (conceptual) | Sí | Depende | Concepto teórico |

---

## Ejemplo Completo Integrando Conceptos

```sql
-- Tabla departamentos
CREATE TABLE departments (
    dept_id SERIAL PRIMARY KEY,
    dept_code VARCHAR(10) UNIQUE,  -- Candidate key
    dept_name VARCHAR(100) UNIQUE   -- Candidate key
);

-- Tabla empleados
CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    passport_number VARCHAR(20) UNIQUE,  -- Candidate key
    email VARCHAR(100) UNIQUE,           -- Candidate key
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    dept_id INTEGER REFERENCES departments(dept_id)  -- Foreign Key
);

-- Tabla asignaciones (Composite Key)
CREATE TABLE assignments (
    emp_id INTEGER REFERENCES employees(emp_id),
    project_code VARCHAR(20),
    role VARCHAR(50),
    assigned_date DATE,
    PRIMARY KEY (emp_id, project_code)  -- Composite Primary Key
);
```

---

## Frases Clave del Instructor

> *"Si no tuvieran estas llaves o integridad referencial, pueden tener órdenes huérfanas que no sabemos a quién pertenecen."*

> *"El 99.9% de los casos deben tener llaves primarias en sus tablas."*

> *"Traten de no depender de terceros para su llave primaria. Es mejor tener un ID independiente y controlado por nosotros."*

> *"El FK debe tener exactamente el mismo tipo de dato que la PK a la que referencia. Si no, sería imposible garantizar la relación."*

> *"Una llave no es más que un constraint. Un constraint es una restricción."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Integridad referencial** | Garantiza que los datos relacionados sean consistentes |
| **Primary Key (PK)** | Identifica cada fila de forma única. Una por tabla. |
| **Foreign Key (FK)** | Apunta a PK de otra tabla. Define relaciones. |
| **Composite Key** | PK con 2+ columnas (ej. asignaciones empleado-proyecto) |
| **Candidate Key** | Alternativas a PK (campos únicos no elegidos como PK) |
| **Super Key** | Conjunto de atributos que identifican únicamente (concepto teórico) |
| **Regla FK-PK** | Mismo tipo de dato entre ambas tablas |
| **Recomendación PK** | Usar IDs propios, no depender de terceros |

---

> **Tip Final del DBA Senior:**
>
> De todos estos conceptos, los que más usarás en tu día a día son **Primary Key** y **Foreign Key**.
>
> **Reglas que sigo en producción:**
> - Toda tabla tiene una `PRIMARY KEY` (idealmente `SERIAL` o `BIGSERIAL` para empezar, `UUID` si es distribuido)
> - Las `FOREIGN KEY` se crean **siempre** que haya una relación padre-hijo
> - Uso nombres explícitos para constraints (ej. `fk_employees_departments`)
> - Nunca dependo de datos de terceros como PK (el número de pasaporte NO es mi PK)
>
> **Sobre Composite Key:** Son útiles en tablas intermedias (N:N). Pero incluso ahí, muchos DBAs prefieren un `id` artificial como PK y usan `UNIQUE(emp_id, project_id)` para la unicidad. Tiene ventajas cuando otras tablas referencian esta tabla intermedia.
>
> **Próxima clase:** Implementación práctica de relaciones en PostgreSQL usando `REFERENCES`, `ON DELETE CASCADE`, y consultas con `JOIN`.