# Separación de Nombres con SUBSTRING y POSITION

**Objetivos:**

- Aprender a guardar y documentar consultas SQL para uso futuro
- Utilizar `SUBSTRING()` para extraer partes de un texto
- Implementar `POSITION()` para encontrar la ubicación de un carácter
- Combinar `SUBSTRING` y `POSITION` para separar nombres y apellidos
- Manejar correctamente los espacios en la extracción de substrings
- Aplicar `TRIM()` para limpiar espacios no deseados

---

## Guardado y Documentación de Queries

### Buena práctica: Guardar consultas importantes

> *"Estos queries ustedes los pueden ir guardando. Sería lo ideal, específicamente porque esto les va a servir en un futuro."*

| Método de guardado | Ventaja |
|-------------------|---------|
| **Archivos .sql** | Fáciles de versionar (Git), reutilizables |
| **Notas/comentarios en el código** | Explican el propósito cuando regreses meses después |
| **Snippets del editor** | Acceso rápido a consultas frecuentes |

### Comentarios en SQL

```sql
-- Esto es un comentario de una línea

/*
   Esto es un comentario
   de múltiples líneas
*/

SELECT * FROM users;  -- Comentario al final de la línea
```

> **Recomendación del instructor:** "Pónganle los comentarios respectivos. Al finalizar las secciones van a tener el código fuente con algunos queries que vale la pena mencionar."

---

## El Problema: Separar Nombre y Apellido

### Situación inicial

Tenemos una tabla `users` con una columna `name` que contiene nombre y apellido juntos:

| id | name |
|----|------|
| 1 | Nora Smith |
| 2 | Lydia Manning |
| 3 | Patrick Johnson |
| 4 | Kenneth Brown |

**Objetivo:** Separar en `first_name` (nombre) y `last_name` (apellido).

### Desafío

- Los nombres tienen diferentes longitudes
- El espacio es el separador entre nombre y apellido
- Necesitamos encontrar **dónde está el espacio** para cortar

---

## Función POSITION(): Encontrar un Carácter

### Sintaxis

```sql
POSITION('carácter_buscado' IN columna)
```

### ¿Qué devuelve?

| Característica | Valor |
|----------------|-------|
| **Primera posición** | 1 (NO es base cero como en muchos lenguajes) |
| **No encontrado** | 0 |
| **Tipo de dato** | Entero |

### Ejemplos prácticos

```sql
SELECT 
    name,
    POSITION('e' IN name) AS posicion_de_e,
    POSITION(' ' IN name) AS posicion_del_espacio
FROM users;
```

**Resultado:**

| name | posicion_de_e | posicion_del_espacio |
|------|---------------|---------------------|
| Nora Smith | 0 (no tiene 'e') | 5 |
| Lydia Manning | 0 | 6 |
| Patrick Johnson | 9 | 8 |
| Kenneth Brown | 2 | 8 |

> **Tip importante:** `POSITION()` distingue entre mayúsculas y minúsculas. `POSITION('E' IN name)` es diferente de `POSITION('e' IN name)`.

---

## Función SUBSTRING(): Extraer Parte de un Texto

### Sintaxis

```sql
SUBSTRING(columna FROM inicio FOR longitud)
```

### Ejemplo básico

```sql
-- Extraer primeras 5 letras
SELECT name, SUBSTRING(name FROM 1 FOR 5) AS primeras_5 FROM users;
```

**Resultado:**

| name | primeras_5 |
|------|------------|
| Nora Smith | Nora |
| Lydia Manning | Lydia |
| Patrick Johnson | Patric |
| Kenneth Brown | Kenne |

### Parámetros

| Parámetro | Significado | Ejemplo |
|-----------|-------------|---------|
| `FROM inicio` | Posición donde empezar (1 = primera letra) | `FROM 1` |
| `FOR longitud` | Cuántos caracteres extraer | `FOR 3` |

> **Nota:** PostgreSQL también acepta la sintaxis `SUBSTRING(name, inicio, longitud)` que es común en otros motores SQL.

---

## Combinando SUBSTRING y POSITION para Extraer Nombre

### La lógica

Para extraer el **nombre** (todo antes del espacio):

```
POSITION(' ' IN name) → nos da la ubicación del espacio
Necesitamos los caracteres DESDE la posición 1 HASTA (posición_del_espacio - 1)
```

### Fórmula

```sql
SUBSTRING(name FROM 1 FOR (POSITION(' ' IN name) - 1)) AS first_name
```

### ¿Por qué restar 1?

| name | POSITION(' ') | ¿Por qué -1? |
|------|---------------|--------------|
| 'Nora Smith' | 5 | Los caracteres 1-4 son 'Nora' |
| 'Lydia Manning' | 6 | Los caracteres 1-5 son 'Lydia' |

> El espacio está en la posición 5, pero NO queremos incluirlo en el nombre.

### Ejemplo completo

```sql
SELECT 
    name,
    POSITION(' ' IN name) AS espacio_en_posicion,
    SUBSTRING(name FROM 1 FOR (POSITION(' ' IN name) - 1)) AS first_name
FROM users;
```

**Resultado:**

| name | espacio_en_posicion | first_name |
|------|--------------------|------------|
| Nora Smith | 5 | Nora |
| Lydia Manning | 6 | Lydia |
| Patrick Johnson | 8 | Patrick |
| Kenneth Brown | 8 | Kenneth |

---

## Extrayendo el Apellido (Last Name)

### La lógica

Para extraer el **apellido** (todo después del espacio):

```
El apellido empieza en (posición_del_espacio + 1)
Queremos todo hasta el final (sin límite FOR)
```

### Fórmula

```sql
SUBSTRING(name FROM (POSITION(' ' IN name) + 1)) AS last_name
```

> **Nota:** Sin `FOR`, `SUBSTRING` extrae hasta el final del string.

### El problema del espacio inicial

Si usamos directamente `POSITION(' ' IN name) + 1`, el apellido comenzará **inmediatamente después del espacio**, lo cual es correcto:

| name | POSITION | last_name (sin +1) | last_name (con +1) |
|------|----------|-------------------|-------------------|
| 'Nora Smith' | 5 | ' Smith' (con espacio) | 'Smith' (sin espacio) |

**¡Importante!** El +1 es necesario para evitar incluir el espacio en el apellido.

---

## Consulta Completa con Alias

```sql
SELECT 
    name AS nombre_completo,
    SUBSTRING(name FROM 1 FOR (POSITION(' ' IN name) - 1)) AS first_name,
    SUBSTRING(name FROM (POSITION(' ' IN name) + 1)) AS last_name
FROM users;
```

**Resultado:**

| nombre_completo | first_name | last_name |
|----------------|------------|-----------|
| Nora Smith | Nora | Smith |
| Lydia Manning | Lydia | Manning |
| Patrick Johnson | Patrick | Johnson |
| Kenneth Brown | Kenneth | Brown |

---

## Limpiando con TRIM() (Solución Alternativa)

### ¿Por qué podríamos necesitar TRIM?

Si los datos tienen espacios extras al inicio o final, o múltiples espacios:

```sql
-- Ejemplo de datos sucios
'  Nora Smith  '  (espacios al inicio y final)
'Nora  Smith'     (dos espacios entre nombre y apellido)
```

### Usando TRIM para limpiar

```sql
SELECT 
    name,
    TRIM(SUBSTRING(name FROM 1 FOR (POSITION(' ' IN name) - 1))) AS first_name_limpio
FROM users;
```

> **Nota del instructor:** "Esto no es recomendado porque estamos haciendo más trabajo del que realmente necesitamos. Solo déjenlo como referencia."

---

## Errores Comunes y Soluciones

### Error 1: Incluir el espacio en el nombre

```sql
-- ❌ Incorrecto: Incluye el espacio al final
SUBSTRING(name FROM 1 FOR POSITION(' ' IN name))

-- ✅ Correcto: Resta 1 para excluir el espacio
SUBSTRING(name FROM 1 FOR (POSITION(' ' IN name) - 1))
```

### Error 2: Incluir el espacio en el apellido

```sql
-- ❌ Incorrecto: Empieza en el espacio
SUBSTRING(name FROM POSITION(' ' IN name))

-- ✅ Correcto: Empieza después del espacio
SUBSTRING(name FROM (POSITION(' ' IN name) + 1))
```

### Error 3: Olvidar que POSITION NO es base cero

```sql
-- POSITION devuelve 1 para el primer carácter
-- No 0 como en JavaScript, Python, etc.
```

---

## Validación de la Solución

### Verificar que no haya espacios en los resultados

```sql
SELECT 
    name,
    SUBSTRING(name FROM 1 FOR (POSITION(' ' IN name) - 1)) AS first_name,
    SUBSTRING(name FROM (POSITION(' ' IN name) + 1)) AS last_name,
    -- Verificar que no empiecen con espacio
    CASE 
        WHEN SUBSTRING(name FROM (POSITION(' ' IN name) + 1)) LIKE ' %' 
        THEN '⚠️ Tiene espacio al inicio'
        ELSE '✅ Correcto'
    END AS validacion
FROM users;
```

---

## Tarea del Instructor

> *"Necesito que ustedes hagan la separación en ambos (nombre y apellido). First name y last name. Tienen que jugar con estas dos líneas. No tengan que investigar nada. Equivoquense, miren los resultados, eso nos va a servir muchísimo."*

**Requisitos:**
1. Extraer `first_name` (todo antes del espacio)
2. Extraer `last_name` (todo después del espacio)
3. Usar alias `AS first_name` y `AS last_name`
4. No buscar en internet — usar solo lo visto en clase

---

## Frases Clave del Instructor

> *"La computadora hace lo que nosotros le decimos que haga, no lo que nosotros queremos que haga."*

> *"Equivoquense, miren los resultados, eso nos va a servir muchísimo para que aprendamos."*

> *"Si alguien tuvo el ojo y lo notó, posiblemente le sumó uno a la posición. Esa era la solución indicada."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Función principal 1** | `POSITION(carácter IN columna)` → encuentra posición |
| **Función principal 2** | `SUBSTRING(columna FROM inicio FOR longitud)` → extrae texto |
| **First name** | `SUBSTRING(name FROM 1 FOR (POSITION(' ' IN name) - 1))` |
| **Last name** | `SUBSTRING(name FROM (POSITION(' ' IN name) + 1))` |
| **Ajuste clave** | Restar/sumar 1 para excluir el espacio |
| **Base de POSITION** | 1 (NO es base cero) |
| **Limpieza adicional** | `TRIM()` para espacios no deseados |
| **Próxima sesión** | Convertir SELECT en UPDATE para modificar la tabla |

---

> **Tip Final del DBA Senior:**
> 
> La combinación de `SUBSTRING` y `POSITION` es extremadamente poderosa para limpieza de datos. En mis años de experiencia, he usado esto para:
> - Extraer códigos postales de direcciones completas
> - Separar nombres completos mal ingresados
> - Limpiar números de teléfono con formatos inconsistentes
> - Validar formatos de correos electrónicos
> 
> **Sobre la tarea:** No busquen la solución en internet. El valor de este ejercicio está en el proceso de prueba y error. Cuando tengan que hacer esto en un trabajo real (y lo harán), no podrán buscar "cómo separar nombres en SQL" cada vez. Necesitan internalizar la lógica.
> 
> **Pista para la próxima clase:** Lo que aprendieron hoy en `SELECT` se puede convertir fácilmente en un `UPDATE` para poblar las nuevas columnas `first_name` y `last_name`. Ahí es donde estos conceptos pasan de "interesantes" a "indispensables".

