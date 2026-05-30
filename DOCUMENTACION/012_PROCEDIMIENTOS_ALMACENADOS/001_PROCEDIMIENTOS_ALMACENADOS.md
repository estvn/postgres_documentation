# Procedimientos Almacenados (Stored Procedures) — Introducción y Fundamentos

**Objetivos:**

- Comprender qué son los procedimientos almacenados y para qué sirven
- Diferenciar entre funciones y procedimientos almacenados
- Identificar casos de uso prácticos (facturación, procesos delicados)
- Reconocer las ventajas de centralizar lógica en la base de datos
- Preparar el terreno para crear procedimientos almacenados en PostgreSQL

---

## ¿Qué son los Procedimientos Almacenados?

### Definición

Un procedimiento almacenado es un bloque de código PL/pgSQL que **no devuelve un valor** y se utiliza para ejecutar una serie de instrucciones en la base de datos.

> *"Un procedimiento almacenado, ustedes lo van a usar para centralizar algún tipo de procedimiento. Especialmente aquellos que son delicados, donde muy pocas personas pueden realizarlo."*

### Analogía

| Concepto | Analogía |
|----------|----------|
| **Función** | Una calculadora: entra un número, sale un resultado |
| **Procedimiento** | Una receta de cocina: sigue pasos, no necesitas devolver algo específico |

---

## Funciones vs Procedimientos Almacenados

### Comparativa clave

| Característica | Función | Procedimiento Almacenado |
|----------------|---------|-------------------------|
| **Retorno de valor** | ✅ Siempre | ❌ Opcional (no requerido) |
| **Uso en SELECT** | ✅ Sí | ❌ No |
| **Transacciones** | ❌ No puede controlar | ✅ Puede tener COMMIT/ROLLBACK |
| **Propósito** | Calcular y devolver | Ejecutar procesos |
| **Sintaxis** | `RETURNS tipo` | `LANGUAGE plpgsql` (sin RETURNS) |
| **Llamada** | `SELECT funcion()` | `CALL procedimiento()` |

> *"Los procedimientos almacenados no regresan un valor a diferencia de las funciones."*

---

## ¿Por Qué Usar Procedimientos Almacenados?

### Ventajas principales

| Ventaja | Explicación |
|---------|-------------|
| **Centralización** | Un solo procedimiento usado por múltiples aplicaciones |
| **Seguridad** | Control de acceso granular (ejecutar sin ver datos) |
| **Rendimiento** | Menos datos viajando por la red |
| **Mantenibilidad** | Cambiar la lógica en un solo lugar |
| **Atomicidad** | Operaciones complejas como una sola transacción |

### Caso de uso típico: Facturación

> *"Hay un procedimiento de facturación en la empresa que es muy delicado. Muy pocas personas tienen que poder mandar llamar ese procedimiento."*

| Sin procedimiento | Con procedimiento |
|------------------|-------------------|
| Cada aplicación tiene su lógica | Una sola lógica centralizada |
| Cambios requieren modificar N apps | Cambios en un solo lugar |
| Múltiples puntos de error | Un solo punto validado |

---

## Centralización de Lógica

### El problema de la redundancia

Si tienes múltiples aplicaciones (web, móvil, API, scripts) que realizan la misma operación:

```
App Web ──┐
App Móvil ┼──→ Lógica duplicada (4 veces)
API      ──┤
Script   ──┘
```

### La solución: Procedimiento almacenado

```
App Web ──┐
App Móvil ┼──→ Procedimiento Almacenado (1 vez)
API      ──┤
Script   ──┘
```

> *"Si ustedes tienen muchas aplicaciones que usan el mismo procedimiento, al actualizar el procedimiento, ustedes no tienen que ir a tocar código en cada aplicación."*

---

## Ventajas en Detalle

### 1. Rendimiento

| Sin procedimiento | Con procedimiento |
|------------------|-------------------|
| Múltiples consultas desde app | Todo se procesa en la BD |
| Muchos viajes de red | Un solo CALL |
| Datos viajan de ida y vuelta | Solo parámetros y confirmación |

> *"La base de datos ya tiene toda la data en general. Es más rápido que ustedes tengan que estar trayendo información de un registro, otro registro, otro registro."*

### 2. Seguridad

| Nivel | Sin procedimiento | Con procedimiento |
|-------|------------------|-------------------|
| Acceso a tablas | Necesitas permisos en tablas | Solo necesitas permisos para ejecutar |
| Exposición de datos | Las apps ven datos internos | Apps solo ven resultado |
| Control | Muchos puntos de acceso | Un solo punto controlado |

> *"Menos personas tienen acceso a la base de datos directamente. Ustedes se lavan las manos: si algo sale mal, no fue su culpa, fue culpa de quien escribió el procedimiento."*

### 3. Mantenibilidad

| Situación | Sin procedimiento | Con procedimiento |
|-----------|------------------|-------------------|
| Cambiar lógica de negocio | Modificar N aplicaciones | Modificar 1 procedimiento |
| Arreglar un bug | Buscar en todos los lugares | Un solo lugar |
| Pruebas unitarias | Probar cada aplicación | Probar un procedimiento |

---

## Transacciones y Procedimientos

### Control de transacciones

Dentro de un procedimiento almacenado, puedes controlar transacciones:

```sql
CREATE OR REPLACE PROCEDURE proceso_facturacion()
LANGUAGE plpgsql AS $$
BEGIN
    -- Hacer varias operaciones
    INSERT INTO facturas ...;
    UPDATE inventario ...;
    DELETE FROM carrito ...;
    
    COMMIT;  -- Confirmar todo
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;  -- Revertir todo
        RAISE;
END;
$$;
```

> *"Si algo sale mal, podemos hacer un rollback. Y hasta que todo se hace incorrectamente, impactamos la base de datos en medio de un COMMIT."*

---

## Funciones vs Procedimientos (Ejemplo Comparativo)

### Misma lógica: aumento salarial

**Como función (retorna algo):**

```sql
CREATE FUNCTION calcular_aumento(emp_id INT, porcentaje NUMERIC)
RETURNS NUMERIC AS $$
DECLARE
    nuevo_salario NUMERIC;
BEGIN
    UPDATE employees SET salary = salary * (1 + porcentaje/100)
    WHERE employee_id = emp_id
    RETURNING salary INTO nuevo_salario;
    
    RETURN nuevo_salario;
END;
$$ LANGUAGE plpgsql;

-- Uso
SELECT calcular_aumento(101, 10);
```

**Como procedimiento (no retorna):**

```sql
CREATE PROCEDURE aplicar_aumento(emp_id INT, porcentaje NUMERIC)
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE employees SET salary = salary * (1 + porcentaje/100)
    WHERE employee_id = emp_id;
    
    -- Opcional: RAISE NOTICE 'Aumento aplicado';
END;
$$;

-- Uso
CALL aplicar_aumento(101, 10);
```

---

## Lo Que Veremos en Esta Sección

| Tema | Descripción |
|------|-------------|
| **Creación** | `CREATE OR REPLACE PROCEDURE` |
| **Parámetros** | `IN`, `OUT`, `INOUT` |
| **Llamada** | `CALL nombre_procedimiento(parametros)` |
| **Transacciones** | `COMMIT`, `ROLLBACK` dentro del procedimiento |
| **Manejo de errores** | `EXCEPTION` blocks |
| **Seguridad** | `SECURITY DEFINER` / `SECURITY INVOKER` |

---

## Frases Clave del Instructor

> *"La forma como se crean funciones es básicamente idéntica a cómo se crean los procedimientos almacenados."*

> *"Los procedimientos almacenados no regresan un valor a diferencia de las funciones."*

> *"Si actualizan el procedimiento, indirectamente actualizan todas las demás aplicaciones."*

> *"La base de datos ya tiene toda la data. Es más rápido que tener que traer información de un registro, otro registro."*

> *"Si algo sale mal, no fue su culpa, fue culpa de quien escribió el procedimiento."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Procedimiento almacenado** | Bloque de código que ejecuta procesos (no retorna valor) |
| **Diferencia con función** | Función retorna, procedimiento no necesariamente |
| **Llamada** | `CALL nombre()` en lugar de `SELECT nombre()` |
| **Transacciones** | Puede tener COMMIT/ROLLBACK (funciones no) |
| **Ventaja principal** | Centralizar lógica delicada (facturación, etc.) |
| **Seguridad** | Ejecutar sin acceso directo a tablas |
| **Próxima clase** | Creación práctica de procedimientos almacenados |

---

> **Tip Final del DBA Senior:**
>
> Los procedimientos almacenados han existido por décadas, pero con PostgreSQL 11+ se introdujo la sintaxis oficial `CREATE PROCEDURE`. Antes, se usaban funciones con `RETURNS VOID`.
>
> **Cuándo usar procedimientos (vs funciones):**
>
> | Necesitas | Usa |
> |-----------|-----|
> | Calcular y devolver un valor | Función |
> | Ejecutar una serie de operaciones sin retorno | Procedimiento |
> | Control de transacciones (COMMIT/ROLLBACK) | Procedimiento |
> | Llamada desde aplicación sin esperar resultado | Procedimiento |
>
> **Regla práctica:** Si tu operación modifica datos y no necesitas un valor de retorno específico, usa un procedimiento.
>
> **Próxima clase:** Creación práctica de procedimientos almacenados: parámetros `IN`, `OUT`, `INOUT`, y manejo de transacciones.