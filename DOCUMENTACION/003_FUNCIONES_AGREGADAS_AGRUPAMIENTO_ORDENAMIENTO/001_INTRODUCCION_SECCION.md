# Introducción a la Sección 4 — Funciones Agregadas y Reportes

**Objetivos:**

- Comprender el propósito de las funciones agregadas en SQL
- Reconocer la aplicabilidad de estas funciones en múltiples motores de bases de datos
- Identificar la importancia de generar reportes como tarea fundamental en el trabajo con datos
- Conocer las nuevas cláusulas que se aprenderán (DISTINCT, HAVING, IN)
- Prepararse para trabajar con agrupaciones (GROUP BY), promedios, redondeos y conteos

---

## Sección 4: Funciones Agregadas y Reportes

### ¿Qué vamos a aprender?

| Tema | Descripción |
|------|-------------|
| **Funciones agregadas** | COUNT, SUM, AVG, MIN, MAX |
| **Agrupaciones** | GROUP BY para categorizar datos |
| **DISTINCT** | Eliminar duplicados en resultados |
| **HAVING** | Filtrar después de agrupar (similar a WHERE pero para grupos) |
| **IN** | Filtrar por múltiples valores posibles |
| **Redondeos** | Funciones matemáticas para reportes |
| **Promedios** | Cálculo de medias estadísticas |

> **Tip PostgreSQL (DBA Senior):** Las funciones agregadas son parte del estándar SQL-92 (¡desde hace más de 30 años!). Lo que aprendan aquí funciona en PostgreSQL, MySQL, SQL Server, Oracle, SQLite, y prácticamente cualquier base de datos relacional.

---

## El Contexto Real: Reportes y Peticiones de Información

### ¿Cuál es el trabajo diario con bases de datos?

> *"La gran parte de su trabajo va a ser atender peticiones de información."*

| Situación típica | Ejemplo |
|------------------|---------|
| **Jefe pide un reporte** | "¿Cuántos clientes tenemos por ciudad?" |
| **Analista solicita datos** | "Dame el promedio de ventas del último mes" |
| **Auditoria requiere información** | "Lista los productos con más de 100 unidades vendidas" |
| **Marketing necesita segmentación** | "Cuántos usuarios se registraron cada mes" |

### Flujo de trabajo típico

```
1. Recibir solicitud
        ↓
2. Escribir query SQL
        ↓
3. Ejecutar en pgAdmin / Table Plus / cliente SQL
        ↓
4. Exportar resultados
        ↓
5. Entregar en Excel, CSV o formato requerido
```

> *"Escriben los queries, exportan y tienen ahí su reporte en Excel, en CSV, en lo que necesiten."*

---

## Portabilidad de las Funciones Agregadas

### Compatibilidad entre motores

| Motor | ¿Soporta funciones agregadas estándar? |
|-------|----------------------------------------|
| PostgreSQL | ✅ Sí (completo) |
| MySQL | ✅ Sí |
| MariaDB | ✅ Sí |
| SQL Server | ✅ Sí |
| Oracle | ✅ Sí |
| SQLite | ✅ Sí (básicas) |

> *"Esto se aplica a MySQL, PostgreSQL, MariaDB, SQL Server. Casi cualquier base de datos relacional que soporte SQL soporta estas funciones agregadas."*

### Funciones agregadas estándar ANSI SQL

| Función | Propósito | Ejemplo |
|---------|-----------|---------|
| `COUNT(*)` | Cuenta el número de filas | `COUNT(*) AS total_clientes` |
| `SUM(columna)` | Suma los valores de una columna | `SUM(ventas) AS total_ventas` |
| `AVG(columna)` | Promedio de valores | `AVG(edad) AS edad_promedio` |
| `MIN(columna)` | Valor mínimo | `MIN(precio) AS precio_mas_bajo` |
| `MAX(columna)` | Valor máximo | `MAX(precio) AS precio_mas_alto` |

---

## Nuevas Cláusulas a Aprender

### Resumen de cláusulas en esta sección

| Cláusula | Propósito | ¿Con qué se usa? |
|----------|-----------|------------------|
| **DISTINCT** | Eliminar filas duplicadas | `SELECT DISTINCT columna` |
| **IN** | Filtrar por múltiples valores | `WHERE columna IN (1,2,3)` |
| **GROUP BY** | Agrupar filas para agregación | `GROUP BY categoria` |
| **HAVING** | Filtrar grupos (como WHERE pero post-agregación) | `HAVING COUNT(*) > 10` |
| **ORDER BY** | Ordenar resultados | `ORDER BY total DESC` |

### Diferencia clave: WHERE vs HAVING

| Cláusula | Cuándo se aplica | Ejemplo |
|----------|------------------|---------|
| **WHERE** | Antes de agrupar | `WHERE fecha > '2024-01-01'` |
| **HAVING** | Después de agrupar | `HAVING COUNT(*) > 5` |

---

## Ejemplos Conceptuales de Reportes

### Ejemplo 1: Conteo por categoría

```sql
-- Pregunta del negocio: ¿Cuántos productos hay por categoría?
SELECT 
    categoria,
    COUNT(*) AS cantidad_productos
FROM productos
GROUP BY categoria;
```

### Ejemplo 2: Promedio de ventas

```sql
-- Pregunta del negocio: ¿Cuál es el promedio de ventas por mes?
SELECT 
    EXTRACT(MONTH FROM fecha_venta) AS mes,
    AVG(monto) AS promedio_ventas
FROM ventas
GROUP BY EXTRACT(MONTH FROM fecha_venta);
```

### Ejemplo 3: Filtrar con HAVING

```sql
-- Pregunta del negocio: ¿Qué categorías tienen más de 10 productos?
SELECT 
    categoria,
    COUNT(*) AS cantidad
FROM productos
GROUP BY categoria
HAVING COUNT(*) > 10;
```

### Ejemplo 4: Eliminar duplicados con DISTINCT

```sql
-- Pregunta del negocio: ¿Qué ciudades tienen clientes?
SELECT DISTINCT ciudad FROM clientes;
```

### Ejemplo 5: Filtrar con IN

```sql
-- Pregunta del negocio: Clientes de ciudades específicas
SELECT * FROM clientes 
WHERE ciudad IN ('Santiago', 'Valparaíso', 'Concepción');
```

---

## Exportación de Resultados

### Formatos comunes para reportes

| Formato | Uso típico |
|---------|------------|
| **CSV** | Excel, Google Sheets, importación a otros sistemas |
| **Excel (XLSX)** | Reportes ejecutivos, análisis de datos |
| **JSON** | APIs, aplicaciones web |
| **TXT** | Logs, integraciones simples |

### En pgAdmin

1. Ejecutar query
2. Botón derecho en resultados
3. "Export" o "Save results"
4. Elegir formato

### En Table Plus

1. Ejecutar query
2. Botón "Export" en la barra de resultados
3. Elegir formato y destino

---

## Objetivos de Aprendizaje de la Sección 4

| Al final de esta sección, podrás... |
|--------------------------------------|
| Escribir consultas con funciones agregadas (COUNT, SUM, AVG, MIN, MAX) |
| Agrupar datos con GROUP BY |
| Filtrar grupos con HAVING |
| Eliminar duplicados con DISTINCT |
| Usar IN para filtros múltiples |
| Generar reportes profesionales en formatos exportables |
| Redondear números para presentaciones |
| Calcular promedios y otras estadísticas |

---

## Frases Clave del Instructor

> *"La gran parte de su trabajo va a ser atender peticiones de información."*

> *"Ustedes como saben SQL simplemente van a sentarse, escribir los queries, exportar y tener ahí su reporte en Excel, en CSV, en lo que necesiten."*

> *"Cuando ustedes tienen acceso a una base de datos es porque les van a pedir información. Poder saber cómo extraer esa data, sin importar dónde se encuentre, ustedes van a poder obtener información."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Sección** | 4 del curso |
| **Temas principales** | Funciones agregadas, DISTINCT, HAVING, IN, GROUP BY |
| **Funciones agregadas clave** | COUNT, SUM, AVG, MIN, MAX |
| **Caso de uso principal** | Reportes y peticiones de información |
| **Portabilidad** | Alta (estándar ANSI SQL) |
| **Exportación** | CSV, Excel, formatos varios |
| **Próximo paso** | Práctica con funciones agregadas |

---

> **Tip Final del DBA Senior:**
> 
> La sección 4 es donde el curso pasa de "aprender SQL" a "resolver problemas de negocio con SQL".
> 
> **Mi experiencia:** En mis primeros años como DBA, el 80% de mi tiempo no era administrando la base de datos — era escribiendo consultas para reportes que los analistas no podían hacer por sí mismos. Aprender funciones agregadas fue lo que me hizo pasar de "persona que sabe SQL" a "persona que soluciona problemas".
> 
> **Ventaja competitiva:** La mayoría de las personas pueden hacer un `SELECT * FROM tabla`. Mucho menos pueden hacer un `GROUP BY` con `HAVING` y funciones agregadas. Ese conocimiento es lo que te diferencia.
> 
> **Preparación:** Antes de la próxima clase, tengan lista su base de datos con datos suficientes (mínimo 20-30 registros en una tabla, idealmente más). Las funciones agregadas son más interesantes cuando hay datos variados para agrupar.