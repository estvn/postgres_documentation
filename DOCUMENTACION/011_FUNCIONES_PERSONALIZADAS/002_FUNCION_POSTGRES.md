# Creación de Funciones en PostgreSQL (PL/pgSQL) — Primera Función Práctica

**Objetivos:**

- Aprender a crear funciones personalizadas con `CREATE OR REPLACE FUNCTION`
- Comprender la sintaxis de argumentos y tipos de retorno
- Utilizar la función `RETURN` para devolver valores
- Llamar funciones dentro de consultas `SELECT`
- Conocer las convenciones de nomenclatura para funciones (snake_case)

---

## ¿Por Qué Crear Funciones Personalizadas?

### Propósito

> *"El objetivo de las funciones es facilitarnos la vida, facilitar algún procedimiento que queremos hacer: cálculos, relaciones, obtener promedios, lo que sea."*

| Beneficio | Explicación |
|-----------|-------------|
| **Reutilización** | Una función puede llamarse desde múltiples consultas |
| **Abstracción** | Esconder lógica compleja detrás de un nombre simple |
| **Consistencia** | La misma lógica se aplica en todos lados |
| **Rendimiento** | El cálculo se ejecuta donde están los datos |

---

## Funciones Incorporadas (Built-in) vs Personalizadas

### Ejemplos de funciones incorporadas

```sql
-- GREATEST: devuelve el valor más grande entre varios
SELECT GREATEST(10, 20, 30, 5);  -- Resultado: 30

-- COALESCE: devuelve el primer valor no nulo
SELECT COALESCE(NULL, NULL, 'Hola', 'Mundo');  -- Resultado: 'Hola'
```

### Personalizadas

Podemos crear nuestras propias funciones para necesidades específicas.

> *"Greatest y Coalesce son funciones. Nos van a permitir crear nuestras funciones personalizadas, que se ejecutan directamente dentro de la base de datos."*

---

## Sintaxis Básica de `CREATE FUNCTION`

### Estructura completa

```sql
CREATE OR REPLACE FUNCTION nombre_funcion(param1 tipo, param2 tipo)
RETURNS tipo_retorno AS $$
BEGIN
    -- Cuerpo de la función
    RETURN resultado;
END;
$$ LANGUAGE plpgsql;
```

### Componentes

| Componente | Descripción | Ejemplo |
|------------|-------------|---------|
| `CREATE OR REPLACE FUNCTION` | Crea o actualiza la función | `CREATE OR REPLACE FUNCTION greet_employee` |
| `(param1 tipo, param2 tipo)` | Parámetros de entrada | `(emp_name VARCHAR)` |
| `RETURNS tipo` | Tipo de dato que devuelve | `RETURNS VARCHAR` |
| `AS $$ ... $$` | Delimitador del cuerpo | `AS $$ ... $$` |
| `BEGIN ... END` | Bloque principal | `BEGIN RETURN 'Hola'; END;` |
| `LANGUAGE plpgsql` | Lenguaje de la función | `LANGUAGE plpgsql` |

---

## Convenciones de Nomenclatura

### Snake_case (recomendado)

```sql
-- ✅ Recomendado
CREATE OR REPLACE FUNCTION greet_employee(emp_name VARCHAR)
```

### CamelCase (evitar)

```sql
-- ❌ No seguir esta convención
CREATE OR REPLACE FUNCTION greetEmployee(emp_name VARCHAR)
```

> *"Tratamos de que todo sea minúscula y usar snake_case. No seguiría el estándar de CamelCase."*

### Consideraciones sobre nombres

| Evitar | Por qué |
|--------|---------|
| Nombres reservados | `SELECT`, `TABLE`, `INTEGER` |
| Nombres de columnas existentes | Puede causar ambigüedad |
| Mayúsculas | Inconsistente con el estándar |

---

## Ejemplo 1: Función Simple — Saludar a un Empleado

### Código

```sql
CREATE OR REPLACE FUNCTION greet_employee(emp_name VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN 'Hola ' || emp_name;
END;
$$ LANGUAGE plpgsql;
```

### Explicación

| Línea | Significado |
|-------|-------------|
| `CREATE OR REPLACE FUNCTION greet_employee(emp_name VARCHAR)` | Función que recibe un VARCHAR llamado `emp_name` |
| `RETURNS VARCHAR` | La función devuelve un texto (VARCHAR) |
| `AS $$` | Inicio del cuerpo de la función |
| `BEGIN` | Inicio del bloque de código |
| `RETURN 'Hola ' \|\| emp_name` | Concatena 'Hola ' con el argumento |
| `END;` | Fin del bloque de código |
| `$$ LANGUAGE plpgsql` | Fin del cuerpo, especifica el lenguaje |

---

## Cómo Llamar una Función

### Llamada directa

```sql
SELECT greet_employee('Fernando');
```

**Resultado:** `'Hola Fernando'`

### Llamada dentro de una consulta

```sql
SELECT 
    first_name,
    greet_employee(first_name) AS saludo
FROM employees;
```

**Resultado:**

| first_name | saludo |
|------------|--------|
| Ana | Hola Ana |
| Luis | Hola Luis |
| María | Hola María |

> *"Ustedes pueden hacer un SELECT asterisco FROM employees, tomar el first_name, y usar mi función greet_employee mandándole el first_name."*

---

## Actualización de Funciones (CREATE OR REPLACE)

### Modificar una función existente

```sql
-- Versión original
CREATE OR REPLACE FUNCTION greet_employee(emp_name VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN 'Hola ' || emp_name;
END;
$$ LANGUAGE plpgsql;

-- Actualización: añadir signos de exclamación
CREATE OR REPLACE FUNCTION greet_employee(emp_name VARCHAR)
RETURNS VARCHAR AS $$
BEGIN
    RETURN '¡Hola ' || emp_name || '!';
END;
$$ LANGUAGE plpgsql;
```

### Ventaja de `OR REPLACE`

| Situación | Comportamiento |
|-----------|----------------|
| La función no existe | La crea |
| La función ya existe | La reemplaza (actualiza) |
| Cambio de parámetros | Puede necesitar `DROP FUNCTION` primero |

> *"OR REPLACE podría también actualizar la función. Si quieren volver a actualizar, pueden copiar todo esto, pegarlo en editar, y aquí ya tenemos básicamente todo."*

---

## Dónde Ver las Funciones en Table Plus

### Navegación

1. En el panel lateral, buscar la sección **"Functions"**
2. Refrescar con `Ctrl+R` / `Cmd+R` después de crear

> *"Presiono Ctrl+R y debería de aparecer aquí en este espacio, donde tenemos nuestras funciones."*

---

## Tipos de Retorno Comunes

| Tipo de retorno | Uso | Ejemplo |
|-----------------|-----|---------|
| `VARCHAR` / `TEXT` | Texto | `RETURN 'Hola Mundo'` |
| `INTEGER` | Número entero | `RETURN 42` |
| `NUMERIC` | Número decimal | `RETURN 3.1416` |
| `BOOLEAN` | Verdadero/Falso | `RETURN TRUE` |
| `DATE` | Fecha | `RETURN CURRENT_DATE` |
| `TABLE` | Conjunto de filas | `RETURN QUERY SELECT ...` |

---

## La Sección `DECLARE` (Introducción)

### ¿Para qué sirve?

Para declarar variables locales que se usarán dentro de la función.

```sql
CREATE OR REPLACE FUNCTION example()
RETURNS INTEGER AS $$
DECLARE
    variable1 INTEGER;
    variable2 TEXT := 'valor por defecto';
BEGIN
    -- Usar las variables aquí
    variable1 := 10;
    RETURN variable1;
END;
$$ LANGUAGE plpgsql;
```

> *"Tendríamos aquí las declaraciones (DECLARE) de variables que queremos trabajar a lo largo de nuestro cuerpo."*

Veremos `DECLARE` en detalle en la próxima clase.

---

## Verificación de la Función Creada

### Probar que funciona

```sql
-- Llamada simple
SELECT greet_employee('Carlos');

-- Llamada desde tabla
SELECT 
    id,
    name,
    greet_employee(name) AS greeting
FROM employees
LIMIT 5;
```

---

## Buenas Prácticas para Funciones

| Práctica | ¿Por qué? |
|----------|-----------|
| **Usar snake_case** | Consistente con tablas y columnas |
| **Nombres descriptivos** | `calculate_tax` mejor que `calc` |
| **Especificar tipo de retorno exacto** | Evita errores de tipo |
| **Usar `OR REPLACE`** | Facilita actualizaciones |
| **Documentar funciones complejas** | Comentarios sobre qué hace |
| **Probar con casos borde** | NULLs, valores vacíos, etc. |

---

## Frases Clave del Instructor

> *"El objetivo de las funciones es facilitarnos la vida, facilitar algún procedimiento que queremos hacer: cálculos, relaciones, obtener promedios."*

> *"Create or replace function, seguida del nombre de la función. Tratamos de que todo sea minúscula y usar snake_case."*

> *"Estos son usos súper comunes: crean su función y le mandan basado en el query que se está creando, van a llamar su función."*

> *"Como pueden observar, no es para nada complicado. Una vez sabemos las estructuras para crearlo, es muy similar siempre."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Comando principal** | `CREATE OR REPLACE FUNCTION nombre(param tipo) RETURNS tipo AS $$ ... $$ LANGUAGE plpgsql` |
| **Convención nombres** | `snake_case` |
| **Retorno** | Usar `RETURN valor` dentro de `BEGIN ... END` |
| **Llamar función** | `SELECT nombre_funcion(valor)` |
| **Uso en consultas** | `SELECT campo, funcion(campo) FROM tabla` |
| **Actualizar** | `CREATE OR REPLACE FUNCTION` (mismo nombre) |
| **Próxima clase** | Variables con `DECLARE`, estructuras de control (IF, LOOP) |

---

> **Tip Final del DBA Senior:**
>
> Las funciones en PostgreSQL son una de las características más poderosas y subutilizadas del motor.
>
> **Mi recomendación para empezar:**
> 1. **Empieza con funciones simples** (como `greet_employee`) para entender la sintaxis
> 2. **Gradualmente añade complejidad** (variables, IF, queries)
> 3. **Usa funciones para lógica que se repite** en múltiples consultas
>
> **Ejemplo de función útil para el mundo real:**
> ```sql
> -- Calcular el IVA de un producto
> CREATE OR REPLACE FUNCTION calculate_iva(precio NUMERIC, tasa_iva NUMERIC DEFAULT 0.21)
> RETURNS NUMERIC AS $$
> BEGIN
>     RETURN ROUND(precio * tasa_iva, 2);
> END;
> $$ LANGUAGE plpgsql;
> 
> -- Uso
> SELECT nombre, precio, calculate_iva(precio) AS iva FROM productos;
> ```
>
> **Nota sobre `DECLARE`:** La sección `DECLARE` va entre `AS $$` y `BEGIN`. La veremos en detalle en la próxima clase.
>
> **Próxima clase:** Variables en PL/pgSQL (DECLARE, asignación con `:=`), y estructuras de control básicas (IF-THEN-ELSE).