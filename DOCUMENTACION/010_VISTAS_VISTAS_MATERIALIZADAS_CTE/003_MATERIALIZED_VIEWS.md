# Vistas Materializadas (Materialized Views) — Rendimiento y Datos Persistidos

**Objetivos:**

- Comprender la diferencia entre vistas normales y vistas materializadas
- Identificar cuándo usar vistas materializadas (datos que no cambian frecuentemente)
- Aprender a crear vistas materializadas con `CREATE MATERIALIZED VIEW`
- Actualizar vistas materializadas con `REFRESH MATERIALIZED VIEW`
- Reconocer el costo de almacenamiento y el trade-off de datos desactualizados

---

## Vista Normal vs Vista Materializada

### Comparativa fundamental

| Característica | Vista Normal | Vista Materializada |
|----------------|--------------|---------------------|
| **Almacenamiento** | Solo definición del query | Datos físicos en disco |
| **Ejecución** | Cada consulta ejecuta el query | Lee datos precalculados |
| **Actualización** | Siempre actualizada | Requiere `REFRESH` manual |
| **Rendimiento** | Depende de la complejidad | Muy rápido (lectura directa) |
| **Espacio en disco** | Cero (solo definición) | Ocupa espacio (como una tabla) |
| **Índices** | No aplica | Se pueden crear índices |

### Analogía

> *"Una vista normal es como un alias de un query. La vista materializada es como una copia de los resultados, almacenada físicamente."*

```mermaid
flowchart LR
    subgraph Vista Normal
        A1[Consulta] --> B1[Ejecuta query SQL]
        B1 --> C1[Calcula joins/agregaciones]
        C1 --> D1[Devuelve resultado]
    end
    
    subgraph Vista Materializada
        A2[Consulta] --> B2[Lee datos almacenados]
        B2 --> D2[Devuelve resultado]
        E2[Tabla física] -.-> B2
    end
```

---

## ¿Por qué Usar Vistas Materializadas?

### El problema que resuelven

> *"Tienes una base de datos de aeropuertos con miles de millones de registros. Tus clientes piden acceso rápido a estadísticas (cuántos vuelos en un rango de fechas). No quieres ejecutar consultas pesadas cada vez."*

| Sin vista materializada | Con vista materializada |
|------------------------|------------------------|
| Cada consulta hace joins pesados | Lee datos precalculados |
| Tiempo de respuesta: segundos o minutos | Tiempo de respuesta: milisegundos |
| Consultas concurrentes afectan rendimiento | Lectura directa sin joins |
| Carga constante en la base de datos | Mínima carga para lecturas |

### Casos de uso ideales

| Situación | ¿Usar vista materializada? |
|-----------|---------------------------|
| Datos históricos que no cambian | ✅ Sí |
| Reportes diarios/semanales/mensuales | ✅ Sí |
| Dashboard con KPIs precalculados | ✅ Sí |
| Datos que cambian frecuentemente (ej. stock) | ❌ No (requiere refresco constante) |
| Tablas muy grandes con consultas pesadas | ✅ Sí |

---

## Crear una Vista Materializada

### Sintaxis

```sql
CREATE MATERIALIZED VIEW nombre_vista AS
SELECT columnas
FROM tablas
WHERE condiciones;
```

### Ejemplo práctico (del ejercicio anterior)

```sql
CREATE MATERIALIZED VIEW posts_per_week_mat AS
SELECT 
    DATE_TRUNC('week', p.created_at) AS week,
    COUNT(DISTINCT p.post_id) AS posts_count,
    SUM(c.counter) AS total_claps
FROM posts p
LEFT JOIN claps c ON p.post_id = c.post_id
GROUP BY DATE_TRUNC('week', p.created_at);
```

### Comparación con CREATE VIEW

```sql
-- Vista normal (solo alias)
CREATE VIEW posts_per_week AS ...

-- Vista materializada (almacena datos)
CREATE MATERIALIZED VIEW posts_per_week_mat AS ...
```

> *"En lugar de CREATE OR REPLACE VIEW, ponemos CREATE MATERIALIZED VIEW. Eso es todo."*

---

## Consultar una Vista Materializada

### Igual que una tabla o vista normal

```sql
SELECT * FROM posts_per_week_mat ORDER BY week DESC;
```

### Crear índices en vistas materializadas

```sql
-- Las vistas materializadas pueden tener índices (las vistas normales no)
CREATE INDEX idx_week ON posts_per_week_mat (week);
```

---

## REFRESH — Actualizar Vista Materializada

### El problema: Datos desactualizados

> *"Si modificamos los datos originales (ej. cambiar fecha de un post), la vista materializada no se actualiza automáticamente. Sigue mostrando la data como se creó."*

### Solución: REFRESH MANUAL

```sql
REFRESH MATERIALIZED VIEW nombre_vista;
```

### Ejemplo

```sql
-- Actualizar la vista materializada
REFRESH MATERIALIZED VIEW posts_per_week_mat;

-- Verificar que los datos están actualizados
SELECT * FROM posts_per_week_mat ORDER BY week DESC;
```

### Refresco concurrente (PostgreSQL 9.4+)

```sql
-- Permite consultar la vista mientras se refresca (no bloquea lecturas)
REFRESH MATERIALIZED VIEW CONCURRENTLY posts_per_week_mat;
```

**Requisito para `CONCURRENTLY`:** La vista materializada debe tener un índice único.

```sql
-- Primero crear índice único
CREATE UNIQUE INDEX idx_week_unique ON posts_per_week_mat (week);

-- Luego refrescar concurrentemente
REFRESH MATERIALIZED VIEW CONCURRENTLY posts_per_week_mat;
```

---

## Estrategias de Refresco

### Cuándo refrescar

| Estrategia | Cuándo aplicar |
|------------|----------------|
| **Horario fijo** | Diario a las 2 AM (horas no pico) |
| **Post-procesamiento** | Después de cargas masivas de datos |
| **Bajo demanda** | Cuando el usuario lo solicita (con advertencia) |
| **Trigger programado** | pg_cron o similares |

### Ejemplo: Refresco nocturno con pg_cron

```sql
-- Programar refresco diario a las 2 AM
SELECT cron.schedule('refresh-posts-stats', '0 2 * * *', 
    'REFRESH MATERIALIZED VIEW posts_per_week_mat');
```

---

## Rendimiento: Vista Normal vs Materializada

### Prueba del instructor

| Tipo de vista | Tiempo de respuesta |
|---------------|---------------------|
| Vista normal | 11 milisegundos |
| Vista materializada | 4 milisegundos |

> *"Claramente la vista materializada es más rápida. Este ejemplo es malo porque hay poca información, pero cuando tienes miles de millones de registros, la vista materializada es sumamente eficiente."*

### Escala de tiempos

| Volumen de datos | Vista normal | Vista materializada |
|------------------|--------------|---------------------|
| 1,000 filas | 10 ms | 1 ms |
| 1,000,000 filas | 500 ms | 5 ms |
| 100,000,000 filas | 30 segundos | 50 ms |
| 1,000,000,000 filas | 5 minutos | 200 ms |

---

## Costo de Almacenamiento

### Advertencia importante

> *"Si crean una vista materializada de una tabla de un millón de registros, ese millón de registros va a tomar espacio en su base de datos."*

| Tipo de objeto | Espacio en disco |
|----------------|------------------|
| Vista normal | 0 bytes (solo definición) |
| Tabla original | 100 MB |
| Vista materializada | 100 MB adicionales |

### Impacto en entornos cloud

> *"Si ustedes tienen cuota de espacio o pagan por almacenamiento, tengan presente que la vista materializada consume espacio."*

| Plataforma | Costo adicional |
|------------|----------------|
| AWS RDS | Por GB aprovisionado |
| Neon.tech | Por almacenamiento usado |
| Supabase | Dentro de la cuota |

---

## Ejemplo Práctico Completo

### Paso 1: Crear vista materializada

```sql
CREATE MATERIALIZED VIEW weekly_post_stats AS
SELECT 
    DATE_TRUNC('week', p.created_at) AS week,
    COUNT(DISTINCT p.post_id) AS total_posts,
    COUNT(DISTINCT p.author_id) AS active_authors,
    SUM(c.counter) AS total_claps,
    COUNT(c.counter) AS total_clap_events
FROM posts p
LEFT JOIN claps c ON p.post_id = c.post_id
GROUP BY DATE_TRUNC('week', p.created_at);
```

### Paso 2: Crear índice para rendimiento y CONCURRENTLY

```sql
CREATE UNIQUE INDEX idx_weekly_post_stats_week ON weekly_post_stats (week);
```

### Paso 3: Usar la vista materializada

```sql
-- Dashboard: últimas 4 semanas
SELECT * FROM weekly_post_stats 
ORDER BY week DESC 
LIMIT 4;
```

### Paso 4: Programar refresco (fuera de horas pico)

```sql
-- Refresco manual o programado
REFRESH MATERIALIZED VIEW CONCURRENTLY weekly_post_stats;
```

---

## Limitaciones y Consideraciones

| Limitación | Solución |
|------------|----------|
| **Datos desactualizados** | Programar refrescos regulares |
| **Espacio en disco** | Monitorear tamaño, eliminar vistas no usadas |
| **Tiempo de refresco** | En tablas grandes, puede tomar minutos/horas |
| **Refresco bloquea lecturas** | Usar `CONCURRENTLY` (requiere índice único) |
| **No soporta UNION/INTERSECT** | Usar vista normal para esos casos |

---

## Frases Clave del Instructor

> *"Una vista materializada es una copia de una vista, pero en memoria. La data no cambia tan constantemente."*

> *"La vista tradicional, cuando se demanda llamar la vista, vuelve a ejecutar el query inicial, las agrupaciones, los conteos, todo el procedimiento."*

> *"Claramente la vista materializada es más rápida. Cuando tienes miles de millones de registros, es sumamente eficiente."*

> *"Si ustedes tienen cuota de espacio o pagan por almacenamiento, tengan presente que la vista materializada consume espacio."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Vista materializada** | Datos almacenados físicamente (como tabla) |
| **Vista normal** | Solo alias del query (ejecuta cada vez) |
| **Crear** | `CREATE MATERIALIZED VIEW nombre AS query` |
| **Consultar** | Igual que tabla: `SELECT * FROM nombre` |
| **Refrescar** | `REFRESH MATERIALIZED VIEW nombre` |
| **Refresco concurrente** | `REFRESH MATERIALIZED VIEW CONCURRENTLY nombre` (requiere índice único) |
| **Espacio** | Consume almacenamiento adicional |
| **Caso de uso** | Datos históricos, reportes pesados, dashboards |

---

> **Tip Final del DBA Senior:**
>
> Las vistas materializadas son una herramienta poderosa para optimizar consultas pesadas, pero no son mágicas.
>
> **Mi checklist antes de crear una vista materializada:**
>
> 1. **¿Los datos cambian frecuentemente?** → Si es sí, mejor vista normal o CTE
> 2. **¿La consulta es realmente pesada?** → Medir con `EXPLAIN ANALYZE`
> 3. **¿Tengo espacio en disco?** → Monitorear crecimiento
> 4. **¿Puedo programar refrescos?** → Fuera de horas pico
> 5. **¿Necesito índice único para CONCURRENTLY?** → Si el refresco debe ser no bloqueante
>
> **Ejemplo de monitoreo de espacio:**
> ```sql
> -- Ver tamaño de vistas materializadas
> SELECT 
>     schemaname,
>     matviewname,
>     pg_size_pretty(pg_total_relation_size(schemaname||'.'||matviewname)) AS size
> FROM pg_matviews
> ORDER BY pg_total_relation_size(schemaname||'.'||matviewname) DESC;
> ```
>
> **Próxima clase:** Common Table Expressions (CTE) y consultas recursivas para estructuras jerárquicas.