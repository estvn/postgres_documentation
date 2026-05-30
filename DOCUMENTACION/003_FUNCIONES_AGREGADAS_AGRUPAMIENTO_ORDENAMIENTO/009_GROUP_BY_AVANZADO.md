# Extracción de Dominios de Email y Análisis con GROUP BY + HAVING

**Objetivos:**

- Extraer substrings dinámicos usando `POSITION()` y `SUBSTRING()`
- Contar ocurrencias por dominio utilizando `GROUP BY`
- Aplicar `HAVING` para filtrar dominios con múltiples ocurrencias
- Identificar errores de "falso positivo" al agrupar por columna incorrecta
- Comprender la utilidad de crear funciones personalizadas para tareas repetitivas

---

## El Problema: Analizar Dominios de Email

### Pregunta de negocio

> *"Obtener el dominio del correo electrónico y contar cuántos correos electrónicos tenemos de ese dominio."*

**Ejemplo de datos:**
- `usuario1@roadmap.tk` → dominio `roadmap.tk`
- `usuario2@roadmap.tk` → dominio `roadmap.tk`
- `usuario3@tiz.pl` → dominio `tiz.pl`

**Resultado esperado:**

| dominio | cantidad |
|---------|----------|
| roadmap.tk | 2 |
| tiz.pl | 1 |

---

## Tarea del Instructor

> *"Extraigan el dominio del correo electrónico y lo van a colocar al lado con una columna que se llama 'domain'."*

**Objetivo:** Transformar `first.last@dominio.com` → `dominio.com`

**Pausar el video, intentar resolver, luego continuar.**

---

## Solución Paso a Paso

### Paso 1: Extraer posición del símbolo `@`

```sql
SELECT 
    email,
    POSITION('@' IN email) AS pos_arroba
FROM users;
```

**Resultado:**

| email | pos_arroba |
|-------|------------|
| first.last@roadmap.tk | 10 |
| ... | ... |

### Paso 2: Extraer el dominio (después del @)

```sql
SELECT 
    email,
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain
FROM users;
```

**¿Por qué +1?** Para saltarse el carácter `@` y empezar en la primera letra del dominio.

### Paso 3: Limpiar espacios (si es necesario)

```sql
SELECT 
    email,
    TRIM(SUBSTRING(email FROM POSITION('@' IN email) + 1)) AS domain
FROM users;
```

### Paso 4: Resultado final de la extracción

```sql
SELECT 
    email,
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain
FROM users;
```

| email | domain |
|-------|--------|
| john.doe@roadmap.tk | roadmap.tk |
| jane.smith@tiz.pl | tiz.pl |
| ... | ... |

---

## Contando Usuarios por Dominio

### El error común: GROUP BY por columna incorrecta

```sql
-- ❌ Esto parece correcto pero está mal
SELECT 
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain,
    COUNT(*) AS total
FROM users
GROUP BY email;  -- ¡ERROR! Agrupa por email (único), no por dominio
```

**¿Por qué es un "falso positivo"?**

| Característica | Explicación |
|----------------|-------------|
| `email` es UNIQUE | Cada email es diferente |
| Agrupar por email | Cada grupo tiene 1 usuario |
| El resultado | Muestra 1 para cada email (¡no lo que queremos!) |

> *"El correo electrónico es único. Si agrupas por email, cada grupo tiene exactamente un registro. Es un falso positivo porque parece que funciona, pero no responde la pregunta correcta."*

### La solución correcta: GROUP BY por el dominio extraído

```sql
SELECT 
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain,
    COUNT(*) AS total
FROM users
GROUP BY SUBSTRING(email FROM POSITION('@' IN email) + 1)
ORDER BY domain;
```

**Resultado:**

| domain | total |
|--------|-------|
| roadmap.tk | 4 |
| tiz.pl | 1 |
| ev.pw | 1 |
| ... | ... |

---

## Filtrando con HAVING

### Problema: Solo mostrar dominios con más de 1 usuario

```sql
SELECT 
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain,
    COUNT(*) AS total
FROM users
GROUP BY SUBSTRING(email FROM POSITION('@' IN email) + 1)
HAVING COUNT(*) > 1
ORDER BY total DESC;
```

**Resultado:**

| domain | total |
|--------|-------|
| roadmap.tk | 4 |
| otro.dominio | 5 |
| (solo dominios con >1 usuario) | ... |

> *"HAVING COUNT(*) > 1 — así mostramos solo los dominios con más de una ocurrencia."*

---

## Consulta Completa y Formateada

```sql
SELECT 
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain,
    COUNT(*) AS total_usuarios
FROM users
GROUP BY SUBSTRING(email FROM POSITION('@' IN email) + 1)
HAVING COUNT(*) > 1
ORDER BY total_usuarios DESC, domain ASC;
```

| Cláusula | Propósito |
|----------|-----------|
| `SUBSTRING(...)` | Extrae el dominio del email |
| `COUNT(*)` | Cuenta usuarios por dominio |
| `GROUP BY` | Agrupa por el dominio extraído |
| `HAVING COUNT(*) > 1` | Solo dominios con múltiples usuarios |
| `ORDER BY ... DESC` | Primero los más populares |

---

## Verificación: ¿email es único?

```sql
-- Verificar si hay emails duplicados
SELECT 
    COUNT(*) AS total_registros,
    COUNT(DISTINCT email) AS emails_unicos
FROM users;
```

| total_registros | emails_unicos |
|----------------|---------------|
| 1032 | 1032 |

> *"El correo electrónico es único. Lo sé porque revisé la estructura de la tabla."*

---

## Optimización: Crear una Función Personalizada

### El problema

Escribir `SUBSTRING(email FROM POSITION('@' IN email) + 1)` cada vez es tedioso y propenso a errores.

### La solución: Función reutilizable

```sql
-- Crear función para extraer dominio
CREATE OR REPLACE FUNCTION get_domain(email TEXT)
RETURNS TEXT AS $$
BEGIN
    RETURN SUBSTRING(email FROM POSITION('@' IN email) + 1);
END;
$$ LANGUAGE plpgsql;
```

### Usar la función

```sql
SELECT 
    get_domain(email) AS domain,
    COUNT(*) AS total
FROM users
GROUP BY get_domain(email)
HAVING COUNT(*) > 1;
```

> *"Podemos crear una función personalizada para que cualquier persona con acceso a la base de datos pueda ejecutarla."*

---

## Ejemplos Adicionales

### Ejemplo 1: Contar dominios más comunes

```sql
SELECT 
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain,
    COUNT(*) AS total
FROM users
GROUP BY 1  -- "1" referencia la primera columna del SELECT
ORDER BY total DESC
LIMIT 10;
```

### Ejemplo 2: Dominios con más de 5 usuarios

```sql
SELECT 
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain,
    COUNT(*) AS total
FROM users
GROUP BY domain
HAVING COUNT(*) > 5;
```

### Ejemplo 3: Dominios ordenados alfabéticamente

```sql
SELECT DISTINCT
    SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain
FROM users
ORDER BY domain;
```

---

## Errores Comunes y Soluciones

| Error | Causa | Solución |
|-------|-------|----------|
| Agrupar por `email` en lugar del dominio | Confundir columna original con extracción | Usar la misma expresión en `GROUP BY` |
| Olvidar `+1` en `POSITION` | Incluir el `@` en el resultado | Sumar 1 para saltar el `@` |
| No usar `HAVING` para filtrar agregaciones | Intentar usar `WHERE` con `COUNT(*)` | Usar `HAVING` después de `GROUP BY` |
| No limpiar espacios | Dominios con espacios ocultos | Usar `TRIM()` alrededor de la extracción |

---

## Frases Clave del Instructor

> *"Si ustedes tienen acceso a la base de datos, tienen mucho poder sobre lo que pueden observar. Cualquier cosa que tengan aquí pueden seleccionarla, agruparla, contarla, sumarizarla."*

> *"El correo electrónico es único. Si agrupas por email, cada grupo tiene exactamente un registro. Es un falso positivo."*

> *"Podemos crear una función personalizada para que cualquier persona con acceso a la base de datos pueda ejecutarla."*

> *"No es más complicado que esto. Cuando trabajen en la vida real, van a usar joins, pero la base es lo que hemos visto."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Extraer posición** | `POSITION('@' IN email)` |
| **Extraer substring** | `SUBSTRING(email FROM pos + 1)` |
| **Agrupar correctamente** | `GROUP BY` por expresión de extracción, NO por email |
| **Falso positivo** | Agrupar por columna única hace que todo parezca bien pero está mal |
| **Filtrar agregaciones** | `HAVING COUNT(*) > 1` |
| **Optimización** | Crear función `get_domain()` para reutilizar |
| **Próxima clase** | Subqueries y preparación para la sección final |

---

> **Tip Final del DBA Senior:**
>
> Este ejercicio de extracción de dominios es un ejemplo perfecto de una tarea del mundo real:
>
> **Problema de negocio:** "Queremos saber qué proveedores de email (Gmail, Outlook, dominios personalizados) usan más nuestros usuarios."
>
> **Solución:** Extraer dominio → contar → filtrar → ordenar.
>
> **Lección importante:** El "falso positivo" del `GROUP BY email` es un error muy común. Siempre pregúntate:
> - "¿Por qué estoy agrupando?"
> - "¿Esta columna realmente se repite o es única?"
> - "¿La expresión que quiero en el resultado es la misma que uso en GROUP BY?"
>
> **Función personalizada:** En producción, crear funciones como `get_domain()` es una excelente práctica. Centraliza la lógica, facilita el mantenimiento, y otros analistas pueden usarla sin reescribir la misma lógica compleja cada vez.
>
> **Próxima clase:** Subqueries (subconsultas) — consultas dentro de consultas, útiles para resolver problemas como "encontrar usuarios que tienen más seguidores que el promedio" o "usuarios que están en el top 10% de seguidores".
