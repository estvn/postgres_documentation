# ON DELETE CASCADE — Eliminación en Cascada y Buenas Prácticas con Llaves Primarias

**Objetivos:**

- Comprender el funcionamiento de `ON DELETE CASCADE`
- Diferenciar entre `ON DELETE CASCADE` y `ON UPDATE CASCADE`
- Aplicar `CASCADE` a las Foreign Keys existentes
- Verificar cómo se eliminan automáticamente los registros hijos al borrar el padre
- Reflexionar sobre qué hace una buena llave primaria (poco cambiante)
- Preparar el cierre de la sección y la transición a temas avanzados

---

## El Problema: Eliminar un País con Dependencias

### Estado inicial de Afghanistan

```sql
-- Verificar el país
SELECT * FROM country WHERE Code = 'AFG';

-- Verificar ciudades de Afghanistan
SELECT * FROM city WHERE CountryCode = 'AFG';
-- Resultado: ~3 ciudades

-- Verificar idiomas de Afghanistan
SELECT * FROM countrylanguage WHERE CountryCode = 'AFG';
-- Resultado: varios idiomas (1 oficial, otros no oficiales)
```

### Borrado manual sin CASCADE (tedioso)

```sql
-- Orden correcto: de hijos a padre
DELETE FROM city WHERE CountryCode = 'AFG';
DELETE FROM countrylanguage WHERE CountryCode = 'AFG';
DELETE FROM country WHERE Code = 'AFG';
```

> *"Si ustedes tuvieran que hacer un DELETE en country y otro DELETE en city, no estarían seguros de que alguien ejecutó todos los procedimientos de eliminación."*

---

## ON DELETE CASCADE: La Solución Automática

### ¿Qué hace CASCADE?

Cuando se borra un registro de la tabla padre, PostgreSQL automáticamente borra **todos** los registros hijos que lo referencian.

### Modificar FK existente para usar CASCADE

#### Método manual (SQL)

```sql
-- 1. Eliminar FK existente
ALTER TABLE city DROP CONSTRAINT fk_city_country;

-- 2. Recrear FK con ON DELETE CASCADE
ALTER TABLE city 
ADD CONSTRAINT fk_city_country 
FOREIGN KEY (CountryCode) 
REFERENCES country (Code)
ON DELETE CASCADE;
```

#### Método visual (Table Plus)

1. Ir a estructura de `city`
2. Localizar la Foreign Key
3. Editar la relación
4. En `ON DELETE`, seleccionar `CASCADE`
5. Guardar cambios (`Ctrl+S` / `Cmd+S`)

> *"La opción por defecto lanza un error. Ahora como ya está en cascada, cuando borre el país, se borrarán también las ciudades."*

---

## Probando CASCADE en Acción

### Escenario: Eliminar Afghanistan con CASCADE

```sql
-- Verificar datos antes de eliminar
SELECT COUNT(*) FROM city WHERE CountryCode = 'AFG';     -- > 0
SELECT COUNT(*) FROM countrylanguage WHERE CountryCode = 'AFG'; -- > 0
SELECT COUNT(*) FROM country WHERE Code = 'AFG';         -- 1

-- Eliminar el país (¡en cascada!)
DELETE FROM country WHERE Code = 'AFG';
-- Resultado: "DELETE 1"

-- Verificar que todo desapareció
SELECT COUNT(*) FROM country WHERE Code = 'AFG';        -- 0
SELECT COUNT(*) FROM city WHERE CountryCode = 'AFG';    -- 0
SELECT COUNT(*) FROM countrylanguage WHERE CountryCode = 'AFG'; -- 0
```

### ¿Qué pasó por dentro?

```
DELETE FROM country WHERE Code = 'AFG'
         │
         ▼
┌────────────────────────────────────────┐
│ PostgreSQL detecta FK con ON DELETE    │
│ CASCADE                                 │
└────────────────────────────────────────┘
         │
         ▼
┌────────────────────────────────────────┐
│ 1. Borra todas las city donde         │
│    CountryCode = 'AFG'                 │
└────────────────────────────────────────┘
         │
         ▼
┌────────────────────────────────────────┐
│ 2. Borra todas las countrylanguage    │
│    donde CountryCode = 'AFG'           │
└────────────────────────────────────────┘
         │
         ▼
┌────────────────────────────────────────┐
│ 3. Borra el país 'AFG'                 │
└────────────────────────────────────────┘
```

---

## ON UPDATE CASCADE

### ¿Qué hace?

Cuando se actualiza la llave primaria en la tabla padre, PostgreSQL actualiza automáticamente todas las Foreign Keys que la referencian.

### Ejemplo conceptual

```sql
-- Si Afghanistan cambiara su código de 'AFG' a 'AF'
UPDATE country SET Code = 'AF' WHERE Code = 'AFG';

-- Con ON UPDATE CASCADE:
-- ✅ Todas las city con CountryCode = 'AFG' pasan a tener 'AF'
-- ✅ Todos los countrylanguage con CountryCode = 'AFG' pasan a tener 'AF'
```

### ¿Con qué frecuencia se usa?

> *"El ON UPDATE CASCADE funciona igual que el DELETE. La diferencia es que actualiza en lugar de borrar."*

**Pero importante:** Las llaves primarias **no deberían cambiar frecuentemente**.

---

## ¿Qué hace una Buena Llave Primaria?

### Características de una buena PK

| Característica | Explicación | Ejemplo bueno | Ejemplo malo |
|----------------|-------------|---------------|--------------|
| **Estable / poco cambiante** | No cambia con el tiempo | `employee_id` (correlativo) | `email` (puede cambiar) |
| **Controlada por el sistema** | No depende de terceros | `SERIAL` / `UUID` generado | `passport_number` (gobierno) |
| **Simple** | Generalmente un número o UUID | `id INTEGER` | Texto largo o compuesto |
| **No tiene significado comercial** | No importa si cambia el negocio | `order_id` | `order_number` (puede tener formato) |

### Reflexión sobre el código de país como PK

| Aspecto | `Code` (ej. 'AFG') como PK |
|---------|---------------------------|
| **¿Cambia?** | Rara vez, pero puede cambiar (ej. códigos ISO actualizados) |
| **¿Controlado por nosotros?** | No (depende de ISO) |
| **¿Es buena práctica?** | Aceptable para datos de referencia, no ideal para sistemas transaccionales |

> *"Si ustedes tienen un código que cambia mucho, entonces no es un buen candidato para que sea llave primaria. Sería mejor crearse un correlativo, una secuencia."*

### Ejemplo de mejor práctica

```sql
-- En lugar de usar Code como PK (depende de ISO, puede cambiar)
CREATE TABLE country (
    id SERIAL PRIMARY KEY,      -- ← PK controlada por el sistema
    code CHAR(3) UNIQUE NOT NULL, -- ← Código ISO (puede tener índice único)
    name TEXT NOT NULL
);
```

---

## Resolviendo el Error de countrylanguage

### El problema

Al intentar eliminar Afghanistan, aparecía:

```
ERROR: update or delete on table "country" violates foreign key constraint 
"fk_countrylanguage_country" on table "countrylanguage"
```

### La solución

Aplicar también `ON DELETE CASCADE` a la FK de `countrylanguage`:

```sql
-- Modificar FK de countrylanguage
ALTER TABLE countrylanguage 
DROP CONSTRAINT fk_countrylanguage_country;

ALTER TABLE countrylanguage 
ADD CONSTRAINT fk_countrylanguage_country 
FOREIGN KEY (CountryCode) 
REFERENCES country (Code)
ON DELETE CASCADE;
```

### Después de aplicar ambas FK con CASCADE

```sql
-- Ahora sí, un solo DELETE elimina todo
DELETE FROM country WHERE Code = 'AFG';
-- Elimina: el país + sus ciudades + sus idiomas
```

---

## Resumen de Acciones en FK

| Acción | Sin CASCADE | Con CASCADE |
|--------|-------------|-------------|
| `DELETE` del padre | ❌ Error (si hay hijos) | ✅ Borra hijos automáticamente |
| `UPDATE` de la PK | ❌ Error (si hay hijos) | ✅ Actualiza hijos automáticamente |

### Matriz de decisión

| Tipo de relación | ¿Usar CASCADE? | Razón |
|------------------|----------------|-------|
| `order` → `order_items` | ✅ Sí | Los items no tienen sentido sin la orden |
| `country` → `city` | ⚠️ Depende | ¿La ciudad deja de existir si borras el país de la tabla? |
| `user` → `user_profile` | ✅ Sí | El perfil es parte del usuario |
| `product` → `category` | ❌ No | La categoría puede existir sin productos |

---

## Cierre de la Sección

### ¿Qué hemos aprendido?

| Tema | Estado |
|------|--------|
| Consultas básicas (SELECT, WHERE, ORDER BY) | ✅ Completado |
| Funciones agregadas (COUNT, SUM, AVG, MIN, MAX) | ✅ Completado |
| GROUP BY y HAVING | ✅ Completado |
| Subqueries | ✅ Completado |
| Índices (CREATE INDEX, UNIQUE, compuestos) | ✅ Completado |
| Llaves primarias (PRIMARY KEY) | ✅ Completado |
| Llaves foráneas (FOREIGN KEY) | ✅ Completado |
| ON DELETE CASCADE | ✅ Completado |

### Próxima sección

> *"En la próxima sección vamos a trabajar creando unas tablas basadas en la base de datos actual. Por ejemplo: los continentes, los idiomas. Vamos a migrar data de una tabla a otra. Son cosas que suceden en el día a día trabajando con base de datos."*

**Temas adelantados:**
- Crear tablas normalizadas (ej. tabla `continent`)
- Migrar datos de texto repetido a relaciones
- `INSERT INTO ... SELECT` (migración)
- Actualizar esquemas sin perder información

---

## Frases Clave del Instructor

> *"Si ustedes tuvieran que hacer un DELETE en country y otro en city, no estarían seguros de que alguien ejecutó todos los procedimientos de eliminación."*

> *"Con ON DELETE CASCADE, con que se borre el país, la base de datos ya sabe que tiene que eliminar todo lo demás."*

> *"Si ustedes tienen un código que cambia mucho, entonces no es un buen candidato para que sea llave primaria."*

> *"No se preocupen si destruyen todo. Estamos con una base de datos para destruirla y jugar con ella. Ese es el objetivo."*

> *"El código fuente de todo lo que hemos hecho va a estar en el próximo artículo: los queries, los resultados de las tareas, el respaldo."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **ON DELETE CASCADE** | Borra automáticamente los hijos cuando se borra el padre |
| **ON UPDATE CASCADE** | Actualiza automáticamente los hijos cuando cambia la PK del padre |
| **Sintaxis** | `ON DELETE CASCADE` al crear/alterar FK |
| **Modificar FK existente** | `DROP CONSTRAINT` → `ADD CONSTRAINT` con `CASCADE` |
| **Buena PK** | Estable, controlada por sistema, simple, sin significado comercial |
| **Código de país como PK** | Aceptable para datos de referencia, no ideal para sistemas transaccionales |
| **Próxima sección** | Normalización, migración de datos, nuevas tablas |

---

> **Tip Final del DBA Senior:**
>
> Esta sesión cierra el ciclo de integridad referencial. Hemos cubierto PK, FK, índices y CASCADE.
>
> **Mi filosofía sobre CASCADE:**
>
> ```sql
> -- Uso CASCADE cuando la relación es de "composición":
> CREATE TABLE order_items (
>     order_id INTEGER REFERENCES orders(id) ON DELETE CASCADE,
>     ...
> );
> 
> -- NO uso CASCADE cuando la relación es de "referencia":
> CREATE TABLE city (
>     country_code CHAR(3) REFERENCES country(code) ON DELETE RESTRICT,
>     ...
> );
> ```
>
> **Sobre llaves primarias cambiantes:** El instructor tiene toda la razón. Un `id` numérico auto-generado (`SERIAL` o `IDENTITY`) es casi siempre mejor que depender de códigos externos. La única excepción son tablas de referencia muy estables (como días de la semana, meses).
>
> **Preparación para la próxima sección:** Antes de empezar, asegúrense de tener un backup de la base de datos actual o confíen en que el instructor les dará un dump limpio. Vamos a modificar estructuras y migrar datos — operaciones comunes en el día a día de un DBA o desarrollador.