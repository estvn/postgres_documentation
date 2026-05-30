# CTE Recursivo con Estructura Jerárquica — Organigrama de Empleados

**Objetivos:**

- Crear una tabla con estructura jerárquica (empleados que reportan a otros)
- Insertar datos manteniendo relaciones de reporting
- Comprender la dificultad de consultar jerarquías sin recursividad
- Preparar el terreno para implementar un CTE recursivo que resuelva el problema

---

## Creación de la Tabla `employees`

### Estructura de la tabla

```sql
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    reports_to INTEGER
);
```

### Significado de las columnas

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id` | SERIAL | Identificador único del empleado |
| `name` | VARCHAR(100) | Nombre del empleado |
| `reports_to` | INTEGER | ID del jefe a quien reporta (NULL si es el máximo jefe) |

> *"`reports_to` es la persona a la cual le va a reportar, y va a ser el ID respectivo."*

---

## Inserción de Datos (Jerarquía)

### Estructura organizacional

```
Nivel 1 (Jefes máximos)
├── Carlos (ID 1) [no reporta a nadie]
└── Carla (ID 10) [no reporta a nadie]

Nivel 2 (Reportan a Carlos)
├── Susana (ID 2) → reports_to = 1
└── Juan (ID 3) → reports_to = 1

Nivel 3
├── Pedro (ID 4) → reports_to = 3 (Juan)
└── Melisa (ID 5) → reports_to = 3 (Juan)
└── Carmen (ID 6) → reports_to = 2 (Susana)

Nivel 4
└── Ramiro (ID 7) → reports_to = 5 (Melisa)

Nivel 5
├── Fernando (ID 8) → reports_to = 7 (Ramiro)
└── Eduardo (ID 9) → reports_to = 7 (Ramiro)
```

### Código de inserción (en orden)

```sql
-- Nivel 1: Jefes máximos
INSERT INTO employees (id, name, reports_to) VALUES (1, 'Carlos', NULL);
INSERT INTO employees (id, name, reports_to) VALUES (10, 'Carla', NULL);

-- Nivel 2: Reportan a Carlos
INSERT INTO employees (id, name, reports_to) VALUES (2, 'Susana', 1);
INSERT INTO employees (id, name, reports_to) VALUES (3, 'Juan', 1);

-- Nivel 3
INSERT INTO employees (id, name, reports_to) VALUES (4, 'Pedro', 3);
INSERT INTO employees (id, name, reports_to) VALUES (5, 'Melisa', 3);
INSERT INTO employees (id, name, reports_to) VALUES (6, 'Carmen', 2);

-- Nivel 4
INSERT INTO employees (id, name, reports_to) VALUES (7, 'Ramiro', 5);

-- Nivel 5
INSERT INTO employees (id, name, reports_to) VALUES (8, 'Fernando', 7);
INSERT INTO employees (id, name, reports_to) VALUES (9, 'Eduardo', 7);
```

### Verificar los datos

```sql
SELECT * FROM employees ORDER BY id;
```

**Resultado:**

| id | name | reports_to |
|----|------|------------|
| 1 | Carlos | NULL |
| 2 | Susana | 1 |
| 3 | Juan | 1 |
| 4 | Pedro | 3 |
| 5 | Melisa | 3 |
| 6 | Carmen | 2 |
| 7 | Ramiro | 5 |
| 8 | Fernando | 7 |
| 9 | Eduardo | 7 |
| 10 | Carla | NULL |

---

## El Problema: Encontrar Todos los Subordinados

### Consulta manual (limitada)

```sql
-- Nivel 1: Subordinados directos de Carlos
SELECT * FROM employees WHERE reports_to = 1;
-- Resultado: Susana (2), Juan (3)

-- Nivel 2: Subordinados de los subordinados de Carlos
SELECT * FROM employees WHERE reports_to IN (2, 3);
-- Resultado: Pedro (4), Melisa (5)

-- Nivel 3: Subordinados de nivel 3
SELECT * FROM employees WHERE reports_to IN (4, 5);
-- Resultado: Ramiro (7)

-- Nivel 4: Subordinados de nivel 4
SELECT * FROM employees WHERE reports_to IN (7);
-- Resultado: Fernando (8), Eduardo (9)
```

### El problema de hacerlo manualmente

| Problema | Explicación |
|----------|-------------|
| **Propenso a errores** | Hay que escribir múltiples consultas |
| **No es dinámico** | Si la jerarquía cambia, hay que modificar |
| **Limitado a niveles fijos** | No sirve para profundidad variable |
| **Difícil de mantener** | Muy verboso, difícil de leer |

> *"Si ustedes quisieran todo el árbol (toda la estructura de la empresa), mucha suerte porque va a ser muy propenso a errores."*

---

## La Solución Manual con UNION (No Recomendada)

```sql
-- Búsqueda manual de todos los subordinados de Carlos
SELECT * FROM employees WHERE reports_to = 1
UNION
SELECT * FROM employees WHERE reports_to IN (2, 3)
UNION
SELECT * FROM employees WHERE reports_to IN (4, 5)
UNION
SELECT * FROM employees WHERE reports_to IN (7);
```

**Resultado:** Susana, Juan, Pedro, Melisa, Ramiro, Fernando, Eduardo

### Limitaciones de este enfoque

| Limitación | Explicación |
|------------|-------------|
| **Número fijo de niveles** | Hay que saber la profundidad máxima |
| **No escala** | Si hay 100 niveles, es imposible |
| **Frágil** | Si cambia la jerarquía, los IDs pueden variar |
| **Duplicados** | Puede haber repeticiones mal manejadas |

---

## Representación Visual del Árbol

```
Carlos (1) ─────────────────────────────────────────────────┐
    │                                                       │
    ├── Susana (2)                                          │
    │       └── Carmen (6)                                  │
    │                                                       │
    └── Juan (3)                                            │
            ├── Pedro (4)                                  │
            │                                               │
            └── Melisa (5)                                 │
                    └── Ramiro (7)                        │
                            ├── Fernando (8)              │
                            └── Eduardo (9)               │
                                                           │
Carla (10) ─────────────────────────────────────────────────┘
```

---

## ¿Qué Necesitamos?

### Requerimiento

> *"Quiero todos los subordinados de Carlos. Esto incluye a Susana, Juan, y también a todos los que reportan a ellos, recursivamente."*

### Consulta deseada

```sql
-- Si pudiéramos hacer algo como:
WITH RECURSIVE ... 
SELECT * FROM employees WHERE manager_id = 1 AND include_all_descendants = true;
```

### Lo que viene

En la próxima clase implementaremos el **CTE recursivo** que resuelve este problema de manera elegante, sin importar la profundidad de la jerarquía.

---

## Frases Clave del Instructor

> *"El objetivo es que nos enfoquemos propiamente en el query recursivo. La estructura de la tabla va a ser bien sencilla."*

> *"Si ustedes quisieran todo el árbol de la empresa, mucha suerte porque eso va a ser muy propenso a errores."*

> *"Un primer nivel o segundo nivel tal vez no es muy complicado. Un tercer, cuarto, quinto nivel ya se vuelve verdaderamente un infierno."*

> *"Esto se puede resolver con un query recursivo, que va a ser mucho más fácil."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Tabla** | `employees` (id, name, reports_to) |
| **Relación jerárquica** | `reports_to` referencia a `id` (NULL = jefe máximo) |
| **Jefes máximos** | Carlos (id=1), Carla (id=10) |
| **Profundidad del árbol** | 5 niveles (Carlos → Juan → Melisa → Ramiro → Fernando/Eduardo) |
| **Problema** | Encontrar todos los subordinados (directos e indirectos) |
| **Solución manual** | Múltiples UNIONs (no escalable) |
| **Solución óptima** | CTE recursivo (próxima clase) |

---

> **Tip Final del DBA Senior:**
>
> La tabla `employees` con una columna `reports_to` es el patrón clásico para representar jerarquías en SQL. Se conoce como **tabla auto-referenciada** o **relación recursiva**.
>
> **Características de este diseño:**
> - Simple y fácil de entender
> - Permite profundidad arbitraria (teóricamente infinita)
> - Requiere consultas recursivas para navegar el árbol
> - El NULL representa la raíz del árbol (jefe máximo)
>
> **Alternativas a este diseño:**
>
> | Modelo | Ventajas | Desventajas |
> |--------|----------|--------------|
> | `reports_to` (adjacency list) | Simple, fácil de insertar | Requiere CTE recursivo para consultar |
> | `path` (materialized path) | Consultas más simples | Más complejo de mantener |
> | `lft` / `rgt` (nested set) | Consultas muy rápidas | Costoso de insertar/actualizar |
> | `closure table` | Flexible, soporta múltiples jerarquías | Tabla adicional, más espacio |
>
> Para este curso, el modelo `reports_to` es perfecto para aprender CTE recursivos.
>
> **Próxima clase:** Implementación del CTE recursivo para obtener todos los subordinados de Carlos (o cualquier empleado).