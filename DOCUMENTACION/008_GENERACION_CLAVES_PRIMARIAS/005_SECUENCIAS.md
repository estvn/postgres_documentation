# Secuencias (SEQUENCES) — Creación, Uso y Gestión de Valores Automáticos

**Objetivos:**

- Comprender qué son las secuencias y cómo funcionan independientemente de las tablas
- Crear secuencias manualmente con `CREATE SEQUENCE`
- Utilizar `nextval()` para obtener el siguiente valor (avanza la secuencia)
- Utilizar `currval()` para obtener el valor actual sin avanzar
- Configurar opciones de secuencia (`START`, `INCREMENT`, `MAXVALUE`, `CYCLE`)
- Asociar una secuencia a una columna como valor por defecto

---

## ¿Qué es una Secuencia?

Una **secuencia** es un objeto de base de datos independiente que genera números únicos en orden. No está atada a ninguna tabla específica, aunque puede usarse como valor por defecto.

> *"La secuencia nos permite asignar números correlativos, saltando de 2 en 2 o como queramos. Es similar al IDENTITY, pero aquí tenemos un poco más de control: podemos consultar el valor actual y el siguiente."*

### Ventajas de usar secuencias directamente

| Ventaja | Explicación |
|---------|-------------|
| **Control explícito** | Puedes obtener el siguiente ID antes de insertar |
| **Compartir entre tablas** | Una misma secuencia puede alimentar múltiples tablas |
| **Inspección** | Puedes ver `currval()` y `nextval()` en cualquier momento |
| **Reserva de valores** | Una vez consumido, queda reservado |

---

## Crear una Secuencia

### Sintaxis básica

```sql
CREATE SEQUENCE nombre_secuencia;
```

### Ejemplo

```sql
CREATE SEQUENCE user_sequence;
```

### Opciones de configuración

```sql
CREATE SEQUENCE user_sequence
    START WITH 1        -- Valor inicial (por defecto 1)
    INCREMENT BY 1      -- Incremento (por defecto 1)
    MINVALUE 1          -- Valor mínimo
    MAXVALUE 1000000    -- Valor máximo
    CYCLE;              -- Al llegar al máximo, vuelve a empezar
```

### Opciones disponibles

| Opción | Descripción | Por defecto |
|--------|-------------|-------------|
| `START WITH N` | Valor inicial | 1 |
| `INCREMENT BY N` | Cuánto aumenta cada vez | 1 |
| `MINVALUE N` | Valor mínimo (para `CYCLE`) | 1 |
| `MAXVALUE N` | Valor máximo | `NO MAXVALUE` (9223372036854775807) |
| `CACHE N` | Cuántos valores precargar | 1 |
| `CYCLE` | Reinicia al llegar al máximo | `NO CYCLE` |

### Tipos de datos de secuencia

| Tipo | Rango | Tamaño |
|------|-------|--------|
| `SMALLINT` | -32,768 a 32,767 | 2 bytes |
| `INTEGER` | -2.1B a 2.1B | 4 bytes |
| `BIGINT` | -9.2×10¹⁸ a 9.2×10¹⁸ | 8 bytes |

---

## Funciones de Secuencia

### nextval() — Obtener y avanzar

```sql
SELECT nextval('user_sequence');
```

**Comportamiento:**
- Devuelve el siguiente valor disponible
- **Avanza** la secuencia (el valor queda consumido)
- Si es la primera vez, devuelve el `START WITH`

### currval() — Valor actual (sin avanzar)

```sql
SELECT currval('user_sequence');
```

**Comportamiento:**
- Devuelve el último valor devuelto por `nextval()` en la sesión actual
- ❌ **Error** si no se ha llamado a `nextval()` antes

### Ejemplo de uso

```sql
-- Primera llamada a nextval() → 1
SELECT nextval('user_sequence');  -- 1

-- currval() muestra el último valor devuelto
SELECT currval('user_sequence');  -- 1

-- Siguiente nextval() avanza a 2
SELECT nextval('user_sequence');  -- 2

-- currval() ahora muestra 2
SELECT currval('user_sequence');  -- 2
```

### Orden de evaluación en SELECT

```sql
-- ¿Qué pasa si llamamos primero currval() y después nextval()?
SELECT 
    currval('user_sequence'),  -- Primero se ejecuta (error si no hay nextval previo)
    nextval('user_sequence');  -- Luego se ejecuta
```

> *"Tengan presente que una vez llaman a nextval(), ese valor ya fue utilizado. No se puede recuperar (excepto reiniciando la secuencia, lo cual no es recomendado)."*

---

## Ver Secuencias Existentes

### En Table Plus
- Atajo: `Ctrl+P` (Windows) / `Cmd+P` (Mac)
- Buscar: "sequences"

### En SQL

```sql
-- Ver todas las secuencias
SELECT * FROM pg_sequences;

-- Ver una secuencia específica
SELECT * FROM user_sequence;
```

---

## Eliminar una Secuencia

```sql
DROP SEQUENCE nombre_secuencia;
```

**Ejemplo:**

```sql
DROP SEQUENCE user_sequence;
```

---

## Usar una Secuencia en una Tabla

### Crear tabla con valor por defecto desde secuencia

```sql
CREATE TABLE users6 (
    user_id INTEGER DEFAULT nextval('user_sequence') PRIMARY KEY,
    username VARCHAR(50)
);
```

### Insertar datos (usando la secuencia automáticamente)

```sql
-- El ID se genera automáticamente desde la secuencia
INSERT INTO users6 (username) VALUES ('Fernando');  -- user_id = nextval()
INSERT INTO users6 (username) VALUES ('Melisa');    -- user_id = nextval() + 1
```

### Insertar con ID manual (posible, como con SERIAL)

```sql
-- Insertar manualmente (no se recomienda, crea huecos)
INSERT INTO users6 (user_id, username) VALUES (10, 'Carlos');

-- La secuencia sigue avanzando independientemente
INSERT INTO users6 (username) VALUES ('Ana');  -- user_id = próximo de la secuencia
```

---

## El Problema de los Huecos (Gaps)

### ¿Qué pasa si una inserción falla?

```sql
-- Insertar un ID que ya existe
INSERT INTO users6 (user_id, username) VALUES (2, 'Juan');
-- ❌ Error: duplicate key

-- Aunque falló, la secuencia ya llamó a nextval()
-- El próximo INSERT usará el siguiente número (no reutiliza el fallido)
INSERT INTO users6 (username) VALUES ('Luis');  -- user_id = 3 (o el que sigue)
```

> *"La secuencia se intentó llamar, se llamó, aunque no se grabó la fila. El valor ya está consumido y no se puede recuperar."*

---

## Secuencias Cíclicas (CYCLE)

### ¿Qué hace CYCLE?

Cuando la secuencia alcanza `MAXVALUE`, vuelve a empezar desde `MINVALUE`.

```sql
CREATE SEQUENCE ciclo_seq
    START WITH 1
    INCREMENT BY 1
    MAXVALUE 5
    CYCLE;
```

**Comportamiento:**

| Llamada | Valor devuelto |
|---------|----------------|
| 1 | 1 |
| 2 | 2 |
| 3 | 3 |
| 4 | 4 |
| 5 | 5 |
| 6 | 1 (reinicia) |
| 7 | 2 |

> *"Si ustedes quieren hacer llaves compuestas (año + secuencia), CYCLE es muy útil. Por ejemplo, 2024-001, 2024-002..."*

---

## Comparativa: SEQUENCE vs SERIAL vs IDENTITY

| Característica | `SEQUENCE` manual | `SERIAL` | `IDENTITY` |
|----------------|-------------------|----------|------------|
| **Independiente de tabla** | ✅ Sí | ❌ No (asociada) | ❌ No (asociada) |
| **Compartir entre tablas** | ✅ Sí | ❌ No | ❌ No |
| **Inspeccionar valores** | ✅ Sí (`currval`) | ⚠️ Limitado | ⚠️ Limitado |
| **Control de incremento** | ✅ Sí | ✅ Sí | ✅ Sí |
| **CYCLE** | ✅ Sí | ❌ No | ❌ No |
| **Simplicidad** | ⚠️ Compleja | ✅ Simple | ✅ Simple |

---

## Resumen de Sintaxis

| Operación | Código |
|-----------|--------|
| Crear secuencia | `CREATE SEQUENCE nombre;` |
| Crear con opciones | `CREATE SEQUENCE nombre START WITH 100 INCREMENT BY 2 MAXVALUE 1000 CYCLE;` |
| Siguiente valor | `SELECT nextval('nombre');` |
| Valor actual | `SELECT currval('nombre');` |
| Eliminar secuencia | `DROP SEQUENCE nombre;` |
| Usar en tabla | `columna INTEGER DEFAULT nextval('nombre')` |

---

## Frases Clave del Instructor

> *"La secuencia nos permite asignar números correlativos, es similar al IDENTITY, pero aquí tenemos un poco más de control."*

> *"Una vez ustedes llaman a nextval(), ese valor ya fue utilizado. No se puede recuperar."*

> *"Si quieren hacer llaves compuestas (año + secuencia), CYCLE es muy útil."*

> *"La secuencia es un objeto independiente. Puede ser usada por múltiples tablas."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Crear secuencia** | `CREATE SEQUENCE nombre;` |
| **Siguiente valor** | `nextval('nombre')` (avanza y reserva) |
| **Valor actual** | `currval('nombre')` (sin avanzar) |
| **Opciones** | `START WITH`, `INCREMENT BY`, `MAXVALUE`, `CYCLE` |
| **Eliminar** | `DROP SEQUENCE nombre;` |
| **Uso en tabla** | `DEFAULT nextval('nombre')` |
| **Huecos** | `nextval()` avanza incluso si el INSERT falla |
| **Próxima clase** | Resumen de la sección y cierre |

---

> **Tip Final del DBA Senior:**
>
> Las secuencias manuales son menos comunes hoy en día porque `SERIAL` e `IDENTITY` simplifican el 99% de los casos. Pero hay escenarios donde las secuencias manuales son la mejor herramienta.
>
> **Cuándo usar secuencias manuales:**
>
> ```sql
> -- 1. Compartir la misma secuencia entre múltiples tablas
> CREATE SEQUENCE global_id_seq;
> CREATE TABLE orders (id BIGINT DEFAULT nextval('global_id_seq'), ...);
> CREATE TABLE invoices (id BIGINT DEFAULT nextval('global_id_seq'), ...);
>
> -- 2. Números de factura con reinicio anual (CYCLE)
> CREATE SEQUENCE invoice_num_seq 
>     START WITH 1 
>     INCREMENT BY 1 
>     MAXVALUE 999999 
>     CYCLE;
> -- En la aplicación: YEAR || '-' || nextval('invoice_num_seq')
>
> -- 3. IDs no consecutivos por razones de negocio (ej. saltar de 10 en 10)
> CREATE SEQUENCE sparse_id_seq INCREMENT BY 10;
> ```
>
> **Sobre `currval()`:** Solo funciona dentro de la **misma sesión** de base de datos. No puedes ver el `currval()` de otra conexión. Cada sesión tiene su propio "puntero" al último valor que solicitó.
>
> **Próxima clase:** Resumen de la sección sobre generación automática de llaves primarias y ejemplos prácticos integradores.