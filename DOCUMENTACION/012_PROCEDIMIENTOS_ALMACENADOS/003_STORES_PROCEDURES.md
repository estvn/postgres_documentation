# Procedimientos Almacenados — Inserción Controlada y Manejo de Transacciones

**Objetivos:**

- Crear procedimientos almacenados con `CREATE OR REPLACE PROCEDURE`
- Comprender la diferencia en la llamada (`CALL` vs `SELECT` para funciones)
- Implementar lógica de inserción controlada con validaciones
- Utilizar `ROLLBACK` y `COMMIT` dentro de procedimientos
- Depurar procedimientos con `RAISE NOTICE`
- Identificar cuándo usar procedimientos vs funciones

---

## Procedimientos Almacenados vs Funciones

### Diferencia fundamental

| Característica | Función | Procedimiento Almacenado |
|----------------|---------|-------------------------|
| **Retorno** | Siempre retorna un valor | No retorna valor (opcionalmente puede) |
| **Llamada** | `SELECT funcion()` | `CALL procedimiento()` |
| **Transacciones** | No puede controlar | Puede tener `COMMIT`/`ROLLBACK` |
| **Uso en SELECT** | ✅ Sí | ❌ No |

> *"Los procedimientos almacenados no necesariamente van a regresar algo. La misma sintaxis, solo que en lugar de FUNCTION es PROCEDURE."*

---

## Creación de un Procedimiento de Inserción

### Sintaxis básica

```sql
CREATE OR REPLACE PROCEDURE nombre_procedimiento(param1 tipo, param2 tipo)
LANGUAGE plpgsql AS $$
BEGIN
    -- Lógica del procedimiento
END;
$$;
```

### Ejemplo: Insertar región

```sql
CREATE OR REPLACE PROCEDURE insert_region_proc(
    p_region_id INTEGER,
    p_region_name VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO regions (region_id, region_name)
    VALUES (p_region_id, p_region_name);
    
    COMMIT;  -- Confirmar la inserción
END;
$$;
```

---

## Parámetros: Con Nombre vs Sin Nombre

### Sin nombre (usando $1, $2) — No recomendado

```sql
CREATE OR REPLACE PROCEDURE insert_region_proc(INTEGER, VARCHAR)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO regions (region_id, region_name)
    VALUES ($1, $2);  -- $1 = primer parámetro, $2 = segundo
    COMMIT;
END;
$$;
```

> *"Esto es conveniente si es uno o dos argumentos, pero prefiero ponerles nombres para que sea más fácil de leer."*

### Con nombres (recomendado)

```sql
CREATE OR REPLACE PROCEDURE insert_region_proc(
    p_region_id INTEGER,
    p_region_name VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO regions (region_id, region_name)
    VALUES (p_region_id, p_region_name);
    COMMIT;
END;
$$;
```

---

## Llamar un Procedimiento Almacenado

### Sintaxis `CALL`

```sql
CALL insert_region_proc(5, 'Central America');
```

### Verificar resultado

```sql
SELECT * FROM regions;
```

---

## Control de Transacciones: COMMIT y ROLLBACK

### ¿Por qué son importantes?

> *"Esto es bien conveniente porque hacemos transacciones que nos ayudan a revertir en caso de algún problema."*

| Comando | Efecto |
|---------|--------|
| `COMMIT` | Confirma todos los cambios, se vuelven permanentes |
| `ROLLBACK` | Revierte todos los cambios de la transacción actual |

### Ejemplo con validación y ROLLBACK

```sql
CREATE OR REPLACE PROCEDURE insert_region_proc_safe(
    p_region_id INTEGER,
    p_region_name VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    -- Verificar si ya existe
    IF EXISTS (SELECT 1 FROM regions WHERE region_id = p_region_id) THEN
        RAISE NOTICE 'Región % ya existe, no se insertará', p_region_id;
        ROLLBACK;
        RETURN;
    END IF;
    
    INSERT INTO regions (region_id, region_name)
    VALUES (p_region_id, p_region_name);
    
    COMMIT;
    RAISE NOTICE 'Región % insertada correctamente', p_region_name;
END;
$$;
```

---

## Depuración con RAISE NOTICE

### Mostrar valores durante la ejecución

```sql
CREATE OR REPLACE PROCEDURE debug_example(p_id INTEGER, p_name VARCHAR)
LANGUAGE plpgsql AS $$
BEGIN
    RAISE NOTICE 'Parámetro 1 (ID): %', p_id;
    RAISE NOTICE 'Parámetro 2 (Name): %', p_name;
    
    -- También se puede acceder por posición ($1, $2)
    RAISE NOTICE 'Usando $1: %, $2: %', $1, $2;
    
    -- ... resto del código
END;
$$;
```

**Resultado al llamar:**

```
NOTICE: Parámetro 1 (ID): 5
NOTICE: Parámetro 2 (Name): Central America
NOTICE: Usando $1: 5, $2: Central America
```

> *"Podemos usar RAISE NOTICE para ver el valor de la variable y saber qué pasó."*

---

## Ejemplo Completo: Inserción con Validación

```sql
CREATE OR REPLACE PROCEDURE insert_region_controlled(
    p_region_id INTEGER,
    p_region_name VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    -- Depuración: mostrar valores recibidos
    RAISE NOTICE 'Insertando región ID: %, Nombre: %', p_region_id, p_region_name;
    
    -- Validación: evitar duplicados
    IF EXISTS (SELECT 1 FROM regions WHERE region_id = p_region_id) THEN
        RAISE NOTICE 'ERROR: Región con ID % ya existe. No se insertará.', p_region_id;
        ROLLBACK;
        RETURN;
    END IF;
    
    -- Inserción
    INSERT INTO regions (region_id, region_name)
    VALUES (p_region_id, p_region_name);
    
    -- Confirmar
    COMMIT;
    RAISE NOTICE 'Región insertada exitosamente.';
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error inesperado: %', SQLERRM;
        ROLLBACK;
END;
$$;
```

---

## ¿Por Qué Usar Procedimientos para Inserción?

### Beneficios de centralizar inserciones

| Beneficio | Explicación |
|-----------|-------------|
| **Seguridad** | Los usuarios no tienen acceso directo a las tablas |
| **Validaciones** | Lógica de negocio centralizada |
| **Auditoría** | Puedes registrar quién insertó qué |
| **Mantenimiento** | Cambiar la lógica en un solo lugar |

> *"A mis desarrolladores o personas que no confío, les doy mi procedimiento almacenado para que lo utilicen. No les doy acceso directo a la inserción de mis tablas."*

---

## Procedimientos con Múltiples Operaciones

```sql
CREATE OR REPLACE PROCEDURE transfer_employee(
    p_employee_id INTEGER,
    p_new_department_id INTEGER
)
LANGUAGE plpgsql AS $$
BEGIN
    -- Iniciar transacción implícita
    RAISE NOTICE 'Transfiriendo empleado % al departamento %', p_employee_id, p_new_department_id;
    
    -- Actualizar empleado
    UPDATE employees 
    SET department_id = p_new_department_id
    WHERE employee_id = p_employee_id;
    
    -- Registrar la transferencia (tabla de auditoría)
    INSERT INTO transfer_log (employee_id, new_department_id, transfer_date)
    VALUES (p_employee_id, p_new_department_id, CURRENT_DATE);
    
    -- Si llegamos aquí, todo está bien
    COMMIT;
    RAISE NOTICE 'Transferencia completada exitosamente.';
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error en transferencia: %', SQLERRM;
        ROLLBACK;
END;
$$;
```

---

## Ver Procedimientos en Table Plus

### Dónde encontrarlos

Después de crear el procedimiento, presiona `Ctrl+R` / `Cmd+R` para refrescar.

> *"Procedimiento almacenado, presiono Ctrl+R y van a ver que aquí ya tenemos el procedimiento almacenado."*

---

## Resumen de Sintaxis

| Operación | Código |
|-----------|--------|
| Crear procedimiento | `CREATE OR REPLACE PROCEDURE nombre(param tipos)` |
| Cuerpo | `LANGUAGE plpgsql AS $$ BEGIN ... END; $$` |
| Llamar | `CALL nombre(parametros)` |
| Confirmar cambios | `COMMIT;` |
| Revertir cambios | `ROLLBACK;` |
| Depurar | `RAISE NOTICE 'Mensaje %', variable;` |

---

## Frases Clave del Instructor

> *"La ventaja es que si al día de mañana necesitan hacer un cambio, es más fácil venir aquí a hacer el cambio en la base de datos."*

> *"Si tienen muchos programas que hacen exactamente el mismo trabajo, es más fácil llamarlo desde un procedimiento almacenado."*

> *"A mis desarrolladores les doy el procedimiento almacenado, no les doy acceso directo a la inserción de mis tablas."*

> *"Es bien conveniente porque hacemos transacciones que nos ayudan a revertir en caso de algún problema."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Comando** | `CREATE OR REPLACE PROCEDURE` |
| **Parámetros** | Con nombre (`p_nombre`) o posicional (`$1`, `$2`) |
| **Llamada** | `CALL nombre(parametros)` |
| **Transacciones** | `COMMIT` (confirmar) / `ROLLBACK` (revertir) |
| **Depuración** | `RAISE NOTICE` |
| **Diferencia con función** | Procedimiento NO retorna valor (pero puede tener OUT params) |
| **Ventaja** | Centralizar lógica, seguridad, transacciones |

---

> **Tip Final del DBA Senior:**
>
> Los procedimientos almacenados son ideales para operaciones que **modifican datos** y donde el control transaccional es importante.
>
> **Cuándo usar procedimientos:**
>
> | Escenario | ¿Procedimiento? |
> |-----------|-----------------|
> | Insertar una factura y actualizar inventario | ✅ Sí (múltiples operaciones) |
> | Calcular el IVA de un producto | ❌ No (mejor función) |
> | Transferir dinero entre cuentas | ✅ Sí (requiere transacción) |
> | Validar email antes de insertar | ⚠️ Puede ser función o procedimiento |
>
> **Diferencia clave con funciones:** Las funciones se ejecutan dentro de una transacción más grande. Los procedimientos pueden tener sus propias transacciones con `COMMIT` y `ROLLBACK`.
>
> **Próxima clase:** Continuación con procedimientos almacenados más complejos y ejemplos prácticos.