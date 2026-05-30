# Gestión de Secuencias — ALTER SEQUENCE y Manejo de IDs Duplicados

**Objetivos:**

- Comprender qué son las secuencias (SEQUENCE) y cómo funcionan con columnas SERIAL
- Identificar errores de duplicados por conflicto de secuencias
- Aprender a usar `ALTER SEQUENCE` para reiniciar o modificar secuencias
- Explorar la gestión visual de secuencias en pgAdmin
- Reflexionar sobre buenas prácticas con secuencias (no reutilizar IDs)

---

## El Problema: Secuencias Fuera de Sincronía

### Escenario

Después de migraciones, drops y recreaciones de tablas, la secuencia puede tener un valor menor que los IDs existentes.

```sql
-- Intentar insertar un nuevo continente
INSERT INTO continent (name) VALUES ('North Asia');
```

**Posible error:**
```
ERROR: duplicate key value violates unique constraint "continent_pkey"
DETAIL: Key (code)=(8) already exists.
```

### ¿Qué pasó?

| Elemento | Valor actual |
|----------|--------------|
| Último ID usado en la tabla | 8 (Central America) |
| Próximo valor de la secuencia | 8 (intentando reutilizar) |
| Resultado | ❌ Conflicto de duplicado |

> *"La secuencia intentó usar el 8, pero el 8 ya existe en la tabla. Por eso el error."*

---

## ¿Por qué Ocurre?

### Comportamiento de SECUENCE con SERIAL

```sql
-- Cuando creas una tabla con SERIAL, PostgreSQL crea:
-- 1. Una columna INTEGER
-- 2. Una secuencia (nombre_tabla_columna_seq)
-- 3. Un valor por defecto que obtiene el siguiente valor de la secuencia
```

### Causas comunes de desincronización

| Causa | Explicación |
|-------|-------------|
| `INSERT` manual con ID específico | No actualiza la secuencia |
| `DELETE` de filas | La secuencia no retrocede |
| `TRUNCATE` | Reinicia la secuencia (si se usa `RESTART IDENTITY`) |
| `DROP` y `CREATE` de tabla | Nueva secuencia, pero datos migrados |

> *"Yo he trabajado con esta secuencia varias veces, he hecho varios DROPs y otras cosas. Por eso puede fallar."*

---

## Solución 1: Dejar que la Secuencia Siga

### Comportamiento natural

```sql
-- Si falla al insertar 'North Asia' (usando secuencia 8)
-- El número 8 ya se "consumió" aunque el INSERT falló

-- El próximo INSERT usará 9
INSERT INTO continent (name) VALUES ('North Asia');
-- Ahora code = 9
```

> *"Cada vez que se intenta asignar la secuencia, la secuencia se ejecuta. Si se usó, ya no se vuelve a utilizar y viene el siguiente número."*

### ¿Es malo tener IDs no consecutivos?

| ID | Nombre |
|----|--------|
| 1 | Africa |
| 2 | Antarctica |
| ... | ... |
| 7 | South America |
| 8 | Central America |
| 9 | North Asia (nuevo) |

**No hay problema.** Los IDs solo necesitan ser únicos, no consecutivos.

---

## Solución 2: Reiniciar la Secuencia (ALTER SEQUENCE)

### Sintaxis básica

```sql
ALTER SEQUENCE nombre_secuencia RESTART WITH nuevo_valor;
```

### Ejemplo práctico

```sql
-- Reiniciar la secuencia para que empiece en 9 (después del último ID usado)
ALTER SEQUENCE continent_code_seq RESTART WITH 9;
```

### Encontrar el nombre de la secuencia

| Método | Cómo hacerlo |
|--------|--------------|
| **Table Plus** | Ver estructura de tabla → sección "Sequences" |
| **pgAdmin** | Navegar a Sequences bajo el esquema |
| **SQL** | `SELECT pg_get_serial_sequence('continent', 'code')` |

```sql
-- Obtener nombre de la secuencia para columna SERIAL
SELECT pg_get_serial_sequence('continent', 'code');
-- Resultado: 'continent_code_seq'
```

---

## ALTER SEQUENCE: Opciones Avanzadas

### Sintaxis completa

```sql
ALTER SEQUENCE nombre_seq
    [INCREMENT [BY] incremento]
    [MINVALUE minimo | NO MINVALUE]
    [MAXVALUE maximo | NO MAXVALUE]
    [START [WITH] inicio]
    [RESTART [WITH] reinicio]
    [CACHE cache]
    [CYCLE | NO CYCLE];
```

### Ejemplos útiles

```sql
-- Reiniciar al valor inicial (1)
ALTER SEQUENCE continent_code_seq RESTART;

-- Reiniciar a un valor específico
ALTER SEQUENCE continent_code_seq RESTART WITH 10;

-- Cambiar el incremento (cada vez suma 2)
ALTER SEQUENCE continent_code_seq INCREMENT BY 2;

-- Cambiar valor mínimo y máximo
ALTER SEQUENCE continent_code_seq MINVALUE 100 MAXVALUE 9999;

-- Hacer que la secuencia vuelva a empezar al llegar al máximo
ALTER SEQUENCE continent_code_seq CYCLE;
```

---

## Solución 3: Manejo Visual en pgAdmin

### Paso a paso

1. **Abrir pgAdmin** (`http://localhost:8080`)
2. **Navegar a Sequences** (debajo del esquema)
3. **Ubicar `continent_code_seq`**
4. **Click derecho → Properties**
5. **Ver/Modificar:**

| Campo | Valor | Significado |
|-------|-------|-------------|
| Current value | 9 | Próximo valor a usar |
| Start value | 1 | Valor inicial |
| Minimum value | 1 | Valor mínimo permitido |
| Maximum value | 9223372036854775807 | Valor máximo (bigint) |
| Increment | 1 | Cuánto aumenta cada vez |
| Cycle | No | ¿Vuelve a empezar al llegar al máximo? |

> *"En pgAdmin, arriba de tablas tenemos Sequences. Podemos ver la definición, el valor actual, inicio, mínimo, máximo y si tiene ciclo."*

---

## Buenas Prácticas con Secuencias

| Práctica | ¿Por qué? |
|----------|-----------|
| **No reiniciar secuencias innecesariamente** | Los IDs solo necesitan ser únicos, no consecutivos |
| **No reutilizar IDs de filas borradas** | Puede causar confusión en logs/auditoría |
| **Dejar que la secuencia siga su curso** | Es más simple y seguro |
| **Si necesitas reiniciar, usa `RESTART WITH`** | Explícito y controlado |
| **Documentar reinicios** | Otros desarrolladores deben saberlo |

> *"Es recomendado que una vez asignan ese número, ya no lo cambien. Estos identificadores son únicos, van a llegar a un punto donde casi no los van a modificar."**

---

## Caso de Uso: Secuencias con Prefijo (Avanzado)

### Ejemplo: Años consecutivos

```sql
-- Crear secuencia que reinicia cada año (con CYCLE)
CREATE SEQUENCE factura_numero_seq
    START WITH 1
    INCREMENT BY 1
    MAXVALUE 99999
    CYCLE;

-- En aplicación: 2024-00001, 2024-00002...
-- En 2025: 2025-00001, 2025-00002...
```

> *"Si quieres hacer una llave compuesta (2019-01, 2020-01), puedes hacer cosas interesantes con secuencias."*

---

## Comparativa: Métodos para Resolver Conflicto de Secuencia

| Método | Cuándo usar | Complejidad |
|--------|-------------|-------------|
| **Insertar y dejar secuencia avanzar** | No importa si hay huecos | Baja |
| `ALTER SEQUENCE RESTART WITH` | Necesitas IDs exactos (ej. integración con otro sistema) | Media |
| `TRUNCATE ... RESTART IDENTITY` | Vaciar tabla y empezar de cero | Baja |
| `SETVAL()` función | Control preciso del valor | Media |

### Uso de `setval()` (alternativa a ALTER SEQUENCE)

```sql
-- Reiniciar al valor deseado
SELECT setval('continent_code_seq', 9);

-- Ver valor actual
SELECT currval('continent_code_seq');

-- Ver próximo valor sin consumirlo
SELECT nextval('continent_code_seq');
```

---

## Frases Clave del Instructor

> *"La secuencia intentó usar el 8, pero el 8 ya existe en la tabla. Por eso el error."*

> *"Cada vez que se intenta asignar la secuencia, la secuencia se ejecuta. Si se usó, ya no se vuelve a utilizar."*

> *"Es recomendado que una vez asignan ese número, ya no lo cambien. Estos identificadores son únicos."*

> *"En pgAdmin, arriba de tablas tenemos Sequences. Podemos ver la definición, valor actual, inicio, mínimo y máximo."*

> *"Puedes hacer cosas interesantes con secuencias, como llaves compuestas con año y número."**

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Problema** | Secuencia intenta usar ID ya existente (duplicado) |
| **Causa** | Migraciones, DROPs, INSERTs manuales con ID específico |
| **Solución 1** | Dejar que la secuencia avance (habrá huecos, está bien) |
| **Solución 2** | `ALTER SEQUENCE seq_name RESTART WITH nuevo_valor` |
| **Solución 3** | Gestionar desde pgAdmin (Properties → Current value) |
| **Nombre de secuencia típico** | `tabla_columna_seq` (ej. `continent_code_seq`) |
| **Función alternativa** | `setval('nombre_seq', valor)` |
| **Próxima clase** | LEFT JOIN con datos de prueba (continentes nuevos sin países) |

---

> **Tip Final del DBA Senior:**
>
> Las secuencias son una de esas características que parecen simples pero pueden causar dolores de cabeza en migraciones.
>
> **Mi checklist cuando hay problemas de secuencia:**
>
> ```sql
> -- 1. Ver el máximo ID actual en la tabla
> SELECT MAX(code) FROM continent;
> 
> -- 2. Ver el próximo valor de la secuencia
> SELECT nextval('continent_code_seq');
> 
> -- 3. Si nextval() es <= MAX(code), hay conflicto
> -- 4. Ajustar la secuencia
> SELECT setval('continent_code_seq', (SELECT MAX(code) FROM continent));
> 
> -- 5. Verificar
> SELECT nextval('continent_code_seq'); -- Debe ser MAX+1
> ```
>
> **Sobre huecos en IDs:** El instructor tiene razón. No pasa nada si hay huecos. Los IDs solo identifican, no tienen significado. Obsesionarse con IDs consecutivos es una pérdida de tiempo.
>
> **Mejor práctica:** Nunca reinicies secuencias en producción. Si necesitas IDs "limpias" para un reporte, crea una columna de número de secuencia separada (que puedes recalcular). La PK debe ser estable y nunca cambiar.
>
> **Próxima clase:** Usaremos `LEFT JOIN` para ver qué países NO tienen continente (con los nuevos continentes que insertamos como prueba). Esto demostrará el poder de `LEFT JOIN` para encontrar datos huérfanos.