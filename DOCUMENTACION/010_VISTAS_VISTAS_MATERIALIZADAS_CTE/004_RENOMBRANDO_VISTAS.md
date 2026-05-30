# Gestión de Vistas — Renombrado (ALTER VIEW / ALTER MATERIALIZED VIEW)

**Objetivos:**

- Aprender a renombrar vistas normales con `ALTER VIEW ... RENAME TO`
- Diferenciar entre `ALTER VIEW` (vistas normales) y `ALTER MATERIALIZED VIEW` (vistas materializadas)
- Comprender las limitaciones de versiones de PostgreSQL (lo que cambia entre versiones)
- Identificar cuándo es mejor recrear vs renombrar una vista materializada
- Consultar documentación oficial según la versión de PostgreSQL

---

## El Problema: Nombre Incorrecto de Vista

### Situación

Tenemos una vista llamada `comments_per_week` que en realidad muestra **posts** por semana (no comentarios).

| Nombre actual | Debería ser |
|---------------|-------------|
| `comments_per_week` | `posts_per_week` |

> *"Lo que tenemos aquí realmente no son comentarios por semana. Son posts por semana. El nombre está mal."*

---

## Solución 1: Recrear la Vista (CREATE OR REPLACE VIEW)

### Para vistas normales (recomendado si es viable)

```sql
-- Eliminar la vista con nombre incorrecto
DROP VIEW IF EXISTS comments_per_week;

-- Crear nueva vista con nombre correcto
CREATE VIEW posts_per_week AS
SELECT 
    DATE_TRUNC('week', p.created_at) AS week,
    COUNT(DISTINCT p.post_id) AS posts_count,
    SUM(c.counter) AS total_claps
FROM posts p
LEFT JOIN claps c ON p.post_id = c.post_id
GROUP BY DATE_TRUNC('week', p.created_at);
```

### Ventajas de recrear

| Ventaja | Explicación |
|---------|-------------|
| **Control total** | Puedes cambiar la definición si es necesario |
| **Sin errores** | No hay ambigüedad en el proceso |
| **Rápido** | En vistas normales, es instantáneo |

---

## Solución 2: Renombrar la Vista (ALTER VIEW)

### Sintaxis

```sql
ALTER VIEW nombre_actual RENAME TO nombre_nuevo;
```

### Ejemplo práctico

```sql
-- Renombrar vista normal
ALTER VIEW comments_per_week RENAME TO posts_per_week;
```

### Verificar el cambio

```sql
-- Refrescar y verificar
-- (Ctrl+R / Cmd+R en Table Plus)
SELECT * FROM posts_per_week LIMIT 5;
```

---

## El Problema con Vistas Materializadas

### ¿Qué pasa si intentamos ALTER VIEW con una vista materializada?

```sql
-- ❌ Error: comments_per_week_mat no es una vista
ALTER VIEW comments_per_week_mat RENAME TO posts_per_week_mat;
```

**Mensaje de error:**
```
ERROR: "comments_per_week_mat" is not a view
```

### ¿Por qué?

> *"Los conceptos de vistas y vistas materializadas son diferentes en PostgreSQL. No se pueden tratar igual."*

---

## Solución: ALTER MATERIALIZED VIEW

### Sintaxis correcta para vistas materializadas

```sql
ALTER MATERIALIZED VIEW nombre_actual RENAME TO nombre_nuevo;
```

### Ejemplo práctico

```sql
-- Renombrar vista materializada
ALTER MATERIALIZED VIEW comments_per_week_mat RENAME TO posts_per_week_mat;
```

### Verificar el cambio

```sql
-- Refrescar y verificar
SELECT * FROM posts_per_week_mat LIMIT 5;
```

---

## Comparativa de Comandos

| Tipo de objeto | Comando para renombrar |
|----------------|------------------------|
| **Tabla** | `ALTER TABLE nombre RENAME TO nuevo` |
| **Vista normal** | `ALTER VIEW nombre RENAME TO nuevo` |
| **Vista materializada** | `ALTER MATERIALIZED VIEW nombre RENAME TO nuevo` |
| **Secuencia** | `ALTER SEQUENCE nombre RENAME TO nuevo` |
| **Índice** | `ALTER INDEX nombre RENAME TO nuevo` |

---

## Consideración de Versiones de PostgreSQL

### ¿Por qué revisar la documentación por versión?

> *"Entre versiones de PostgreSQL hay cosas que no se pueden hacer. Dependiendo de la versión, cambian los comandos disponibles."*

| Versión | Lo que se puede hacer con ALTER VIEW |
|---------|-------------------------------------|
| **8.x** | Solo cambiar nombre |
| **9.x** | Más opciones (cambiar propietario, esquema) |
| **15/16** | Funcionalidades extendidas |

### Recomendación del instructor

> *"Vayan siempre a usar la documentación basado en la versión de PostgreSQL que están trabajando."*

### Enlaces útiles

| Recurso | Propósito |
|---------|-----------|
| [PostgreSQL ALTER VIEW](https://www.postgresql.org/docs/current/sql-alterview.html) | Documentación oficial de ALTER VIEW |
| [PostgreSQL ALTER MATERIALIZED VIEW](https://www.postgresql.org/docs/current/sql-altermaterializedview.html) | Documentación oficial para vistas materializadas |
| [Versión específica](https://www.postgresql.org/docs/15/index.html) | Cambiar "current" por "15", "14", etc. |

---

## ¿Cuándo Renombrar vs Recrear?

### Matriz de decisión

| Situación | Recomendación | Razón |
|-----------|---------------|-------|
| Vista normal con poca data | Recrear | Simple y rápido |
| Vista normal con lógica compleja | Renombrar | Evitas reescribir el query |
| Vista materializada pequeña | Recrear | Puede ser más simple |
| Vista materializada grande (millones de filas) | Renombrar | Recrear tomaría mucho tiempo |
| Vista materializada con índices | Renombrar | Conservas los índices |

### Ejemplo: Recrear vista materializada grande es costoso

```sql
-- Si la vista materializada tiene millones de filas, el refresco puede tomar minutos/horas
CREATE MATERIALIZED VIEW large_view AS 
SELECT * FROM large_table;  -- Tomó 30 minutos

-- Mejor renombrar que recrear
ALTER MATERIALIZED VIEW large_view RENAME TO large_view_v2;
```

---

## Operaciones Adicionales con ALTER

### Lo que se puede hacer (según versión)

```sql
-- Renombrar columna de vista
ALTER VIEW nombre RENAME COLUMN viejo TO nuevo;

-- Cambiar propietario
ALTER VIEW nombre OWNER TO nuevo_propietario;

-- Cambiar esquema
ALTER VIEW nombre SET SCHEMA nuevo_esquema;

-- Establecer opciones de seguridad
ALTER VIEW nombre SET (security_invoker = true);
```

### Para vistas materializadas

```sql
-- Cambiar propietario
ALTER MATERIALIZED VIEW nombre OWNER TO nuevo_propietario;

-- Cambiar esquema
ALTER MATERIALIZED VIEW nombre SET SCHEMA nuevo_esquema;
```

---

## Buenas Prácticas

| Práctica | Explicación |
|----------|-------------|
| **Nombres descriptivos** | Evita confusiones como `comments_per_week` para posts |
| **Documentar cambios** | Registrar por qué se renombró una vista |
| **Usar versionado** | Mantener scripts de creación/renombrado en Git |
| **Probar en desarrollo** | Antes de ejecutar ALTER en producción |
| **Conocer la versión** | Verificar qué comandos soporta tu PostgreSQL |

---

## Frases Clave del Instructor

> *"Una de las formas más fáciles de resolver un nombre incorrecto es copiar el query y crear una nueva vista con el nombre correcto."*

> *"El problema radica con las vistas materializadas porque toman tiempo en crearse. Si tienen millones de registros, recrear no es viable."*

> *"Entre versiones de PostgreSQL hay cosas que no se pueden hacer. Vayan a la documentación basada en su versión."*

> *"Vistas y vistas materializadas son conceptos diferentes. Para renombrar una vista materializada, usen ALTER MATERIALIZED VIEW."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Renombrar vista normal** | `ALTER VIEW nombre RENAME TO nuevo` |
| **Renombrar vista materializada** | `ALTER MATERIALIZED VIEW nombre RENAME TO nuevo` |
| **Recrear vista normal** | `DROP VIEW` + `CREATE VIEW` (simple) |
| **Recrear vista materializada** | Costoso (puede tomar tiempo) |
| **Documentación** | Usar versión específica de PostgreSQL |
| **Mejor práctica** | Renombrar si es grande, recrear si es pequeña |

---

> **Tip Final del DBA Senior:**
>
> El renombrado de objetos en PostgreSQL es una operación que solo cambia el nombre en los metadatos (catálogo del sistema). Es extremadamente rápida, incluso para vistas materializadas con millones de filas.
>
> **Ejemplo de renombrado seguro:**
> ```sql
> BEGIN;
> 
> -- Verificar existencia
> SELECT matviewname FROM pg_matviews WHERE matviewname = 'old_name';
> 
> -- Renombrar
> ALTER MATERIALIZED VIEW old_name RENAME TO new_name;
> 
> -- Verificar
> SELECT matviewname FROM pg_matviews WHERE matviewname = 'new_name';
> 
> COMMIT;
> ```
>
> **No olvides actualizar:**
> - Consultas que usaban el nombre viejo
> - Documentación del proyecto
> - Scripts de migración
> - Permisos (si se heredan, suelen mantenerse)
>
> **Próxima clase:** Common Table Expressions (CTE) con `WITH` y consultas recursivas.