# Funciones en PostgreSQL (PL/pgSQL) — Introducción y Fundamentos

**Objetivos:**

- Comprender qué son las funciones en PostgreSQL y cuándo usarlas
- Diferenciar entre funciones y procedimientos almacenados
- Aprender la sintaxis básica de PL/pgSQL (el lenguaje de procedimientos de PostgreSQL)
- Identificar las ventajas de procesar datos directamente en la base de datos
- Preparar el terreno para crear funciones con argumentos, variables y estructuras de control

---

## ¿Qué son las Funciones en PostgreSQL?

### Definición

Las funciones en PostgreSQL son bloques de código escritos en PL/pgSQL (u otros lenguajes) que realizan operaciones y **devuelven un valor**.

> *"Las funciones siguen el lenguaje de programación PL/pgSQL. Es muy similar a escribir queries, similar a otros lenguajes de programación como C# o Visual Basic, con IF, THEN, ELSE."*

### ¿Para qué sirven?

| Caso de uso | Ejemplo |
|-------------|---------|
| **Cálculos complejos** | Calcular la edad de una persona a partir de su fecha de nacimiento |
| **Validaciones** | Verificar si un correo electrónico es válido antes de insertar |
| **Transformación de datos** | Convertir formatos, limpiar strings |
| **Reutilización de lógica** | Una función que se usa en múltiples queries |

---

## Funciones vs Procedimientos Almacenados

### Diferencia fundamental

| Característica | Función | Procedimiento Almacenado |
|----------------|---------|-------------------------|
| **Valor de retorno** | ✅ Siempre devuelve un valor | ❌ Puede no devolver nada |
| **Uso en SELECT** | ✅ Puede usarse en `SELECT` | ❌ No se puede usar en `SELECT` |
| **Transacciones** | ❌ No puede controlar transacciones | ✅ Puede tener `COMMIT`/`ROLLBACK` |
| **Propósito** | Calcular y retornar valores | Ejecutar procesos (ej. calcular planilla) |

> *"Una función generalmente va a regresar un valor. Pueden usarla dentro de SELECT para calcular, por ejemplo, la edad de una persona."*

> *"Los procedimientos almacenados tienen por objetivo ejecutar un proceso. Por ejemplo, el cálculo de planilla de empleados. No lo van a usar directamente en un SELECT."*

---

## PL/pgSQL — El Lenguaje de Procedimientos de PostgreSQL

### Características

| Característica | Descripción |
|----------------|-------------|
| **Sintaxis** | Similar a SQL con estructuras de control (IF, LOOP, WHILE) |
| **Variables** | Declaración y uso de variables dentro de la función |
| **Integración** | Puede ejecutar queries SQL y procesar resultados |
| **Rendimiento** | Los cálculos se hacen donde están los datos (más rápido) |

### Estructura básica de una función

```sql
CREATE OR REPLACE FUNCTION nombre_funcion(param1 tipo, param2 tipo)
RETURNS tipo_retorno AS $$
DECLARE
    variable1 tipo;
    variable2 tipo;
BEGIN
    -- Cuerpo de la función
    -- Lógica de negocio
    RETURN resultado;
END;
$$ LANGUAGE plpgsql;
```

---

## ¿Por qué Usar Funciones en la Base de Datos?

### Ventajas

| Ventaja | Explicación |
|---------|-------------|
| **Rendimiento** | El cálculo se hace directamente donde están los datos |
| **Reutilización** | Una función puede usarse en múltiples queries |
| **Consistencia** | La misma lógica se aplica en todos lados |
| **Seguridad** | Puedes dar permisos para ejecutar funciones sin acceso directo a tablas |
| **Menos código en aplicación** | La lógica de negocio se centraliza en la BD |

> *"Para evitar tener que hacer más lógica en el backend o en el frontend, la base de datos lo procesa porque es más rápido que el cálculo se haga directamente en un lugar donde ya tenemos la data a mano."*

### Ejemplo conceptual

```sql
-- En lugar de calcular la edad en la aplicación:
-- SELECT birth_date FROM users; (calcular en Python/Java/JS)

-- Mejor: calcular directamente en la BD
SELECT name, calculate_age(birth_date) AS age FROM users;
```

---

## Componentes de una Función PL/pgSQL

### 1. Declaración de la función

```sql
CREATE OR REPLACE FUNCTION nombre(parametro tipo)
RETURNS tipo_retorno
```

### 2. Delimitador `$$` (dólar-dólar)

Los `$$` permiten escribir el cuerpo de la función sin tener que escapar comillas simples.

```sql
AS $$
    -- Cuerpo de la función
$$;
```

> *"Tiene una cosas como declaración y un símbolo de dólar. Una vez ustedes se acostumbran a verlas, van a ver que tiene sentido."*

### 3. Sección `DECLARE` (opcional)

Declaración de variables locales.

```sql
DECLARE
    variable1 INTEGER;
    variable2 TEXT := 'valor por defecto';
    variable3 DATE;
```

### 4. Sección `BEGIN ... END`

Cuerpo principal de la función, donde va la lógica.

```sql
BEGIN
    -- Código aquí
    RETURN resultado;
END;
```

### 5. Lenguaje `LANGUAGE`

```sql
LANGUAGE plpgsql;
```

---

## Ejemplo Simple (Estructura)

```sql
CREATE OR REPLACE FUNCTION saludar(nombre TEXT)
RETURNS TEXT AS $$
BEGIN
    RETURN 'Hola, ' || nombre || '!';
END;
$$ LANGUAGE plpgsql;
```

**Uso:**

```sql
SELECT saludar('Fernando');
-- Resultado: 'Hola, Fernando!'
```

---

## Lo Que Veremos en Esta Sección

| Tema | Descripción |
|------|-------------|
| **Argumentos** | Cómo recibir parámetros en una función |
| **Variables** | Declaración y uso de variables locales |
| **Queries dentro de funciones** | Ejecutar SELECT y almacenar resultados |
| **Estructuras de control** | IF, CASE, LOOP, WHILE |
| **Manejo de errores** | Excepciones y validaciones |
| **Funciones que retornan tablas** | `RETURNS TABLE` y `RETURNS SETOF` |

---

## Frases Clave del Instructor

> *"Las funciones siguen el lenguaje de programación PL/pgSQL. Es muy similar a otros lenguajes de programación como C# o Visual Basic."*

> *"Una función generalmente va a regresar un valor. Pueden usarla dentro de SELECT para calcular, por ejemplo, la edad de una persona."*

> *"Los procedimientos almacenados tienen por objetivo ejecutar un proceso, no devolver un valor para usar en SELECT."*

> *"La ventaja es que el cálculo se hace directamente en la base de datos, donde ya tenemos la data a mano."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Función** | Bloque de código que devuelve un valor (usable en SELECT) |
| **Procedimiento** | Bloque de código que ejecuta un proceso (no se usa en SELECT) |
| **Lenguaje** | PL/pgSQL (similar a SQL + estructuras de control) |
| **Estructura** | `CREATE FUNCTION ... RETURNS ... AS $$ ... $$ LANGUAGE plpgsql` |
| **Ventaja principal** | Procesar datos donde están almacenados (rendimiento) |
| **Próxima clase** | Creación de funciones prácticas con argumentos y variables |

---

> **Tip Final del DBA Senior:**
>
> Las funciones en PostgreSQL son una herramienta poderosa que a menudo los desarrolladores novatos ignoran.
>
> **Mi regla personal:**
> - Si una lógica se repite en 3 o más lugares → métela en una función
> - Si la lógica requiere datos que ya están en la BD → hazla en la BD
>
> **Ejemplo de función útil:**
> ```sql
> -- Calcular edad exacta en años
> CREATE OR REPLACE FUNCTION calcular_edad(fecha_nacimiento DATE)
> RETURNS INTEGER AS $$
> BEGIN
>     RETURN EXTRACT(YEAR FROM AGE(CURRENT_DATE, fecha_nacimiento));
> END;
> $$ LANGUAGE plpgsql;
> 
> -- Uso
> SELECT nombre, calcular_edad(fecha_nacimiento) AS edad FROM personas;
> ```
>
> **Próxima clase:** Creación de funciones prácticas con argumentos, variables y estructura `DECLARE`.