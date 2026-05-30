# Funciones que Retornan Tablas (RETURNS TABLE) — Introducción

**Objetivos:**

- Comprender cómo crear funciones que retornan una tabla completa (en lugar de un solo valor)
- Definir la estructura de la tabla de retorno con columnas y tipos de datos
- Utilizar `RETURN QUERY` para devolver el resultado de una consulta
- Identificar casos de uso donde las funciones tabla son útiles (seguridad, encapsulamiento)
- Preparar el terreno para funciones más complejas con parámetros

---

## ¿Por Qué una Función que Retorna una Tabla?

### El problema de acceso a datos

> *"Puede que ustedes no le quieran dar acceso a un desarrollador a una vista o tabla directamente, pero sí pueden dar acceso a que ejecute funciones y procedimientos almacenados."*

| Sin función tabla | Con función tabla |
|------------------|-------------------|
| El desarrollador ve la estructura de la tabla | Solo ve el resultado de la función |
| Puede ejecutar cualquier consulta sobre la tabla | Solo ejecuta la lógica predefinida |
| Riesgo de consultas ineficientes | Control total sobre las consultas |
| Exposición de datos sensibles | Encapsulamiento de lógica |

---

## Sintaxis de `RETURNS TABLE`

### Estructura básica

```sql
CREATE OR REPLACE FUNCTION nombre_funcion(parametros)
RETURNS TABLE (
    columna1 tipo1,
    columna2 tipo2,
    columna3 tipo3
) AS $$
BEGIN
    RETURN QUERY SELECT ...;
END;
$$ LANGUAGE plpgsql;
```

### Componentes

| Componente | Propósito |
|------------|-----------|
| `RETURNS TABLE (columnas)` | Define las columnas y tipos de la tabla resultante |
| `RETURN QUERY` | Devuelve el resultado de una consulta SQL |
| `LANGUAGE plpgsql` | Especifica el lenguaje de la función |

---

## Ejemplo Práctico: Unir Países y Regiones

### La consulta base

```sql
SELECT 
    c.country_id,
    c.country_name,
    r.region_name
FROM countries c
INNER JOIN regions r ON c.region_id = r.region_id;
```

### Tipos de datos de las columnas

| Columna | Tabla origen | Tipo de dato |
|---------|--------------|--------------|
| `country_id` | countries | `CHAR(2)` (código de 2 caracteres) |
| `country_name` | countries | `VARCHAR(40)` |
| `region_name` | regions | `VARCHAR(25)` |

---

## Función que Retorna la Tabla

### Código completo

```sql
CREATE OR REPLACE FUNCTION get_countries_with_regions()
RETURNS TABLE (
    country_id CHARACTER(2),
    country_name VARCHAR(40),
    region_name VARCHAR(25)
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        c.country_id,
        c.country_name,
        r.region_name
    FROM countries c
    INNER JOIN regions r ON c.region_id = r.region_id;
END;
$$ LANGUAGE plpgsql;
```

### Llamada a la función

```sql
-- Usar la función como si fuera una tabla
SELECT * FROM get_countries_with_regions();

-- También puedes filtrar
SELECT * FROM get_countries_with_regions() 
WHERE region_name = 'Europe';
```

---

## Comparativa: Función vs Vista

| Aspecto | Vista | Función tabla |
|---------|-------|---------------|
| **Permisos** | Necesitas permisos en tablas subyacentes | Solo necesitas permisos en la función |
| **Parámetros** | ❌ No acepta parámetros | ✅ Puede aceptar parámetros |
| **Lógica compleja** | Solo SQL puro | Puede tener PL/pgSQL (IF, LOOP, variables) |
| **Rendimiento** | Similar (optimizable) | Similar |
| **Mantenimiento** | Más simple | Más flexible |

---

## Función con Parámetros (Avance)

### Ejemplo: Países por región

```sql
CREATE OR REPLACE FUNCTION get_countries_by_region(region_id_param INTEGER)
RETURNS TABLE (
    country_id CHARACTER(2),
    country_name VARCHAR(40)
) AS $$
BEGIN
    RETURN QUERY
    SELECT c.country_id, c.country_name
    FROM countries c
    WHERE c.region_id = region_id_param;
END;
$$ LANGUAGE plpgsql;
```

**Uso:**

```sql
SELECT * FROM get_countries_by_region(1);  -- Región 1 (Europa)
```

---

## RETURN QUERY vs RETURN NEXT

### Dos formas de retornar filas

| Método | Descripción | Uso |
|--------|-------------|-----|
| `RETURN QUERY` | Devuelve el resultado de una consulta completa | Una sola consulta |
| `RETURN NEXT` | Devuelve una fila a la vez (bucle) | Múltiples filas construidas manualmente |

### Ejemplo con `RETURN NEXT`

```sql
CREATE OR REPLACE FUNCTION generate_numbers(n INTEGER)
RETURNS TABLE (num INTEGER) AS $$
DECLARE
    i INTEGER;
BEGIN
    FOR i IN 1..n LOOP
        num := i;
        RETURN NEXT;
    END LOOP;
    RETURN;
END;
$$ LANGUAGE plpgsql;

-- Uso
SELECT * FROM generate_numbers(5);
```

**Resultado:** 1, 2, 3, 4, 5

---

## Ventajas de las Funciones Tabla

| Ventaja | Explicación |
|---------|-------------|
| **Encapsulamiento** | Escondes la complejidad de JOINs y lógica |
| **Seguridad** | Permisos granulares sin exponer tablas |
| **Reutilización** | Un solo lugar para lógica compleja |
| **Parámetros** | Consultas dinámicas con parámetros |
| **Legibilidad** | Nombre descriptivo (`get_countries_with_regions`) |

---

## Limitaciones y Consideraciones

| Limitación | Consideración |
|------------|---------------|
| **Rendimiento** | Funciones complejas pueden ser más lentas |
| **Optimización** | El planificador puede optimizar menos |
| **Depuración** | Más difícil que queries simples |
| **Portabilidad** | Sintaxis específica de PostgreSQL |

---

## Buenas Prácticas

| Práctica | ¿Por qué? |
|----------|-----------|
| **Nombres descriptivos** | `get_countries_by_region` mejor que `f1` |
| **Definir tipos precisos** | Coincidir con las tablas origen |
| **Usar `RETURN QUERY` para consultas** | Más claro que construir fila por fila |
| **Documentar parámetros** | Comentar qué espera la función |
| **Probar casos borde** | Valores NULL, parámetros inválidos |

---

## Frases Clave del Instructor

> *"Puede que no le quieran dar acceso a un desarrollador a una vista o tabla, pero sí pueden dar acceso a funciones y procedimientos almacenados."*

> *"Los campos que van a regresar tienen que definir los tipos de datos aquí. Si es posible, definan la precisión."*

> *"Esto es un simple calentamiento para que entremos en calor en las funciones."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Propósito** | Funciones que retornan tablas (en lugar de un valor) |
| **Sintaxis** | `RETURNS TABLE (col1 tipo1, col2 tipo2) AS $$ ... RETURN QUERY ... $$` |
| **RETURN QUERY** | Devuelve resultado de una consulta SQL |
| **Ventaja** | Encapsulamiento, seguridad, parámetros |
| **Caso de uso** | Unir tablas sin dar acceso directo |
| **Próxima clase** | Funciones más complejas con parámetros y lógica condicional |

---

> **Tip Final del DBA Senior:**
>
> Las funciones que retornan tablas son una excelente alternativa a las vistas cuando necesitas:
>
> 1. **Parámetros dinámicos** (las vistas no aceptan parámetros)
> 2. **Seguridad a nivel de fila** (aplicar lógica según usuario)
> 3. **Lógica compleja** que no puede expresarse en SQL puro
>
> **Ejemplo con seguridad:**

```sql
-- Función que solo muestra empleados de la misma región del usuario
CREATE OR REPLACE FUNCTION get_my_team()
RETURNS TABLE (employee_id INT, employee_name TEXT) AS $$
BEGIN
    RETURN QUERY
    SELECT e.id, e.name
    FROM employees e
    WHERE e.region_id = (SELECT region_id FROM user_roles WHERE user_id = current_user);
END;
$$ LANGUAGE plpgsql;
```

> **Nota sobre `RETURN QUERY`:** Puedes usar múltiples `RETURN QUERY` en la misma función, y PostgreSQL concatenará todos los resultados.

> **Próxima clase:** Procedimientos almacenados (diferencia clave con funciones) y creación práctica.