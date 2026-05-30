# Inserción de Datos (INSERT) — Tarea Práctica y Solución

**Objetivos:**

- Aprender la sintaxis básica de `INSERT INTO`
- Insertar registros manualmente en una tabla existente
- Comprender la diferencia entre especificar columnas o no
- Insertar múltiples registros en una sola sentencia
- Manejar violaciones de restricciones (ej. `UNIQUE`)
- Usar comentarios en SQL para deshabilitar temporalmente código

---

## Tarea Asignada por el Instructor

> *"Intentens hacer una inserción ustedes, así como se ve en este pequeño ejemplo (hoja de atajos, página 3), y traten de insertar un par de nombres. Asegúrense de que los nombres sean menores de 10 caracteres — si no, no se los va a dejar insertar."*

**Requisitos:**
- Insertar al menos 2 nombres
- Todos los nombres deben tener ≤ 10 caracteres (por `VARCHAR(10)`)
- Respetar la restricción `UNIQUE` (nombres no repetidos)

> **Metodología:** Pausar el video, intentar resolver, luego continuar para ver la solución.

---

## Comentarios en SQL

### ¿Por qué comentar código?

Para evitar ejecutar sentencias anteriores mientras se prueba una nueva.

| Tipo de comentario | Sintaxis | Uso |
|--------------------|----------|-----|
| **Línea única** | `-- texto` | PostgreSQL, SQL Server, Oracle |
| **Línea única alternativo** | `# texto` | MySQL (también funciona en PostgreSQL) |
| **Múltiples líneas** | `/* texto */` | Todos los motores SQL |

### Atajo para comentar/descomentar

| Atajo (Mac) | Atajo (Win/Linux) | Efecto |
|-------------|-------------------|--------|
| `⌘/` | `Ctrl+/` | Comenta o descomenta la línea seleccionada |

> **Tip del instructor:** "Si ustedes quieren, pueden seleccionar todo esto y presionar `⌘/` para añadir esos comentarios, para asegurar que no lo vamos a volver a ejecutar."

---

## Sintaxis de INSERT INTO

### Forma 1: Especificando columnas (recomendada)

```sql
INSERT INTO users (name) VALUES ('Melisa');
```

| Ventaja | Explicación |
|---------|-------------|
| Explícito | Sabes exactamente qué columna recibe qué valor |
| Robusto | El orden de las columnas puede cambiar sin romper la inserción |
| Valores nulos | Las columnas omitidas reciben su valor por defecto (o NULL) |

### Forma 2: Sin especificar columnas (no recomendada)

```sql
INSERT INTO users VALUES ('Melisa');
```

| Desventaja | Explicación |
|------------|-------------|
| Depende del orden | Asume que el valor corresponde a la PRIMERA columna definida |
| Frágil | Si la tabla se modifica (nuevas columnas), la inserción falla |
| Poco legible | No queda claro qué valor va a qué columna |

> **Tip PostgreSQL (DBA Senior):** En 10+ años, **siempre** he especificado las columnas en `INSERT`. Es una buena práctica que evita bugs silenciosos. La única excepción son scripts de prueba muy rápidos donde la tabla es trivial.

### Forma 3: Columnas en orden no secuencial

```sql
-- Si la tabla tuviera (id, name, email, created_at)
INSERT INTO users (email, name) VALUES ('ana@mail.com', 'Ana');
```

Esto inserta solo `email` y `name`; `id` y `created_at` tomarían valores por defecto.

---

## Insertar Múltiples Registros

### Sintaxis

```sql
INSERT INTO users (name) VALUES 
    ('Melisa'),
    ('Pedro'),
    ('Carlos'),
    ('Natalia');
```

### Ventajas sobre múltiples INSERT separados

| Comparación | Un INSERT múltiple | Varios INSERT individuales |
|-------------|-------------------|---------------------------|
| **Rendimiento** | ✅ Más rápido (una sola operación) | ❌ N conexiones/transacciones |
| **Atomicidad** | ✅ Todo se inserta o nada | ❌ Algunos pueden fallar, otros no |
| **Legibilidad** | ✅ Compacto | ❌ Repetitivo |

---

## Ejemplo Completo de Inserción

### Tabla existente

```sql
CREATE TABLE users (
    name VARCHAR(10) UNIQUE
);
```

### Inserciones válidas

```sql
-- Forma explícita (recomendada)
INSERT INTO users (name) VALUES ('Melisa');
INSERT INTO users (name) VALUES ('Pedro');
INSERT INTO users (name) VALUES ('Carlos');
INSERT INTO users (name) VALUES ('Natalia');

-- O en un solo INSERT
INSERT INTO users (name) VALUES 
    ('Melisa'),
    ('Pedro'),
    ('Carlos'),
    ('Natalia');
```

### Verificación

```sql
-- Ver todos los registros
SELECT * FROM users;
```

**Resultado esperado:**

| name |
|------|
| Melisa |
| Pedro |
| Carlos |
| Natalia |

---

## Manejo de Errores

### Error 1: Violación de UNIQUE

```sql
INSERT INTO users (name) VALUES ('Melisa');  -- Ya existe
```

**Mensaje de error:**
```
ERROR: duplicate key value violates unique constraint "users_name_key"
DETAIL: Key (name)=('Melisa') already exists.
```

### Error 2: Excede longitud máxima

```sql
INSERT INTO users (name) VALUES ('Anastasia López');  -- 16 caracteres > 10
```

**Mensaje de error:**
```
ERROR: value too long for type character varying(10)
```

### ¿Qué hacer al recibir un error?

| Acción | Explicación |
|--------|-------------|
| **Leer el error** | PostgreSQL da mensajes muy claros |
| **Identificar la causa** | ¿UNIQUE? ¿Longitud? ¿NULL? |
| **Corregir la sentencia** | Cambiar el valor o modificar la tabla |
| **ROLLBACK** (si aplica) | Descartar cambios pendientes |

> **Tip del instructor:** "Tiene que acordarse de esos errores. Lean los errores, son muy, muy útiles."

---

## Flujo de Trabajo Recomendado

```
1. Escribir INSERT en pestaña SQL
                ↓
2. Presionar ⌘/ (Ctrl+/ para comentar sentencias anteriores)
                ↓
3. Presionar ⌘↵ (Ctrl+Enter) para ejecutar
                ↓
4. ¿Error? → Leer mensaje → Corregir → Volver al paso 3
                ↓
5. ✅ Éxito → ⌘R para refrescar la vista de la tabla
                ↓
6. Verificar datos en la tabla
```

---

## Buenas Prácticas para INSERT

| Práctica | ¿Por qué? |
|----------|-----------|
| **Siempre especificar columnas** | Claridad y robustez ante cambios en la tabla |
| **Usar comillas simples para texto** | Estándar SQL (`'Melisa'`, no `"Melisa"`) |
| **Mantener nombres dentro del límite** | Respetar `VARCHAR(n)` definido |
| **Agrupar múltiples INSERT** | Mejor rendimiento y atomicidad |
| **Leer errores antes de preguntar** | El 80% de los errores son auto-explicativos |

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Comando principal** | `INSERT INTO` |
| **Forma recomendada** | `INSERT INTO tabla (columna1, columna2) VALUES (valor1, valor2)` |
| **Múltiples registros** | `VALUES (val1), (val2), (val3)` |
| **Comentarios** | `-- texto` o `/* texto */`; atajo `⌘/` |
| **Errores comunes** | Violación UNIQUE, exceder longitud VARCHAR |
| **Verificación** | `SELECT * FROM users` + `⌘R` para refrescar |
| **Próxima sesión** | Actualizaciones (`UPDATE`) |

---

> **Tip PostgreSQL (DBA Senior):** El `INSERT` múltiple que mostró el instructor es una de mis características favoritas de PostgreSQL. En otros motores como SQL Server, el límite de valores por `INSERT` es menor (1000 por defecto). En PostgreSQL, pueden insertar decenas de miles de filas en un solo `INSERT` sin problemas significativos de rendimiento.

> **Sobre los errores:** No le tengan miedo a los errores. En producción, los errores son tus amigos — te dicen exactamente qué está mal. Un DBA senior pasa más tiempo leyendo logs de errores que escribiendo queries. Aprender a interpretar `ERROR:` es una habilidad en sí misma.

> **Tarea para practicar:**
> ```sql
> -- Intenten estas variaciones:
> INSERT INTO users (name) VALUES ('Ana');      -- ✅ debería funcionar
> INSERT INTO users (name) VALUES ('ana');      -- ✅ diferente? (case-sensitive)
> INSERT INTO users (name) VALUES ('Ana');      -- ❌ UNIQUE violation?
> INSERT INTO users (name) VALUES ('abcdefghijk'); -- ❌ demasiado largo
> ```
> Observen qué funciona y qué falla. Ese es el camino del aprendizaje.

