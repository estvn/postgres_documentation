# Restricciones CHECK — Validando Datos en la Base de Datos

**Objetivos:**

- Comprender el principio "basura entra, basura sale" (GIGO)
- Identificar datos inválidos que la base de datos permite por defecto
- Aprender a crear restricciones `CHECK` para validar datos
- Implementar `CHECK` para evitar valores negativos en áreas o poblaciones
- Diferenciar entre validación en aplicación vs validación en base de datos
- Verificar el funcionamiento de `CHECK` al insertar o actualizar datos inválidos

---

## El Principio: Basura Entra, Basura Sale (GIGO)

> *"Si ustedes permiten basura, basura es lo que van a obtener. Por eso es importante asegurarnos de que este principio se cumpla."*

### Ejemplo de basura en la tabla `country`

| Problema | Dato permitido | ¿Por qué es basura? |
|----------|---------------|---------------------|
| Área negativa | `SurfaceArea = -500` | No existen países con superficie negativa |
| Población negativa | `Population = -1000` | No existe población negativa |
| Año de independencia futuro | `IndepYear = 3000` | No ha ocurrido (todavía) |
| Expectativa de vida > 150 | `LifeExpectancy = 200` | Biológicamente imposible |

> *"El problema de que sea un número negativo en SurfaceArea: ustedes saben que no van a ver países con superficies o extensiones territoriales negativas. Esto es un problema."*

---

## ¿Cómo Prevenir Basura?

| Método | ¿Dónde se aplica? | Ventaja | Desventaja |
|--------|-------------------|---------|-------------|
| **Validación en aplicación** | Código (JavaScript, Python, etc.) | Flexible, mensajes amigables | Se puede omitir, múltiples aplicaciones |
| **Trigger** | Base de datos | Siempre se ejecuta | Más complejo, menos eficiente |
| **CHECK constraint** | Base de datos | Simple, eficiente, declarativo | Validaciones básicas |

> *"Lo ideal sería implementar un constraint especial llamado CHECK. No es más que una o varias verificaciones sobre un campo o varios campos."*

---

## Sintaxis de CHECK

### Opción 1: ALTER TABLE (cuando la tabla ya existe)

```sql
ALTER TABLE nombre_tabla 
ADD CHECK (condición);
```

### Opción 2: En CREATE TABLE (al crear la tabla)

```sql
CREATE TABLE nombre_tabla (
    columna1 tipo_dato,
    columna2 tipo_dato,
    CHECK (condición)
);
```

### Opción 3: Con nombre personalizado (recomendado)

```sql
ALTER TABLE nombre_tabla 
ADD CONSTRAINT nombre_del_check 
CHECK (condición);
```

---

## Ejemplo Práctico: CHECK en SurfaceArea

### Crear el CHECK

```sql
ALTER TABLE country 
ADD CHECK (SurfaceArea >= 0);
```

**Resultado esperado:** `ALTER TABLE`

### Verificar la estructura

En Table Plus/pgAdmin, refrescar y buscar en la sección "Constraints" o "Checks":

| Constraint name | Check condition |
|----------------|-----------------|
| `country_surfacearea_check` | `(SurfaceArea >= 0)` |

---

## El Error Inicial (Muy Educativo)

### Intento fallido con datos inválidos existentes

```sql
-- Si hay algún registro con SurfaceArea negativo
ALTER TABLE country ADD CHECK (SurfaceArea >= 0);
```

**Mensaje de error:**
```
ERROR: check constraint "country_surfacearea_check" is violated by some row
DETAIL: Violating row: (Code=NLD, SurfaceArea=-100, ...)
```

### ¿Qué significa?

| Componente del error | Explicación |
|---------------------|-------------|
| `violated by some row` | Hay al menos un registro que no cumple la condición |
| `SurfaceArea=-100` | El valor negativo específico que causa el problema |
| `DETAIL` | Información de qué registro está mal |

### Solución

```sql
-- 1. Encontrar los registros problemáticos
SELECT Code, Country, SurfaceArea 
FROM country 
WHERE SurfaceArea < 0;

-- 2. Corregir o eliminar los registros inválidos
UPDATE country SET SurfaceArea = 0 WHERE SurfaceArea < 0;

-- 3. Volver a crear el CHECK
ALTER TABLE country ADD CHECK (SurfaceArea >= 0);
```

---

## Prueba del CHECK: Insertar/Actualizar Datos Inválidos

### Intento 1: Insertar área negativa

```sql
-- ❌ Esto debe fallar
UPDATE country SET SurfaceArea = -100 WHERE Code = 'ABW';
```

**Mensaje de error:**
```
ERROR: new row for relation "country" violates check constraint "country_surfacearea_check"
DETAIL: Failing row contains (ABW, -100, Aruba, ...)
```

### Intento 2: Insertar área válida

```sql
-- ✅ Esto debe funcionar
UPDATE country SET SurfaceArea = 193 WHERE Code = 'ABW';
```

### Flujo en Table Plus (auto-commit)

1. Editar celda → poner valor negativo
2. Presionar `Ctrl+S` o `Cmd+S` (COMMIT)
3. ❌ Error: constraint violated
4. Presionar `Ctrl+Z` o `Cmd+Z` (revertir cambio en memoria)

> *"Todavía no he impactado la base de datos, simplemente está pendiente. Cuando hago Ctrl+S, la base de datos impacta y ahí me marca el error."*

---

## Múltiples Condiciones en CHECK

### CHECK con varias condiciones

```sql
ALTER TABLE country 
ADD CHECK (
    SurfaceArea >= 0 
    AND Population >= 0 
    AND LifeExpectancy BETWEEN 0 AND 150
);
```

### CHECK con nombre personalizado (mejor práctica)

```sql
ALTER TABLE country 
ADD CONSTRAINT valid_surface_area 
CHECK (SurfaceArea >= 0);
```

**Ventaja de nombres personalizados:** El mensaje de error incluirá `valid_surface_area` en lugar de un nombre autogenerado.

---

## CHECK vs TRIGGER vs Validación en Aplicación

| Método | Caso de uso | Eficiencia |
|--------|-------------|------------|
| **CHECK** | Validaciones simples (rangos, formatos) | ✅ Muy alta |
| **TRIGGER** | Validaciones entre tablas o complejas | ⚠️ Media |
| **Aplicación** | Mensajes amigables para el usuario | ✅ Flexible, pero puede omitirse |

> *"Podrían ejecutar algún procedimiento o usar un trigger para verificar, pero no es tan eficiente. Lo ideal es CHECK."*

### CHECK no puede hacer todo

| No se puede con CHECK | Se necesita TRIGGER |
|----------------------|---------------------|
| Validar contra otra tabla | Verificar que city exista antes de insertar |
| Validar formatos complejos (expresiones regulares) | Verificar patrones de email complejos |
| Validar dependiendo de fecha actual | `fecha_fin >= CURRENT_DATE` |

---

## Ejemplos Adicionales de CHECK

### Ejemplo 1: Población no negativa

```sql
ALTER TABLE country 
ADD CONSTRAINT positive_population 
CHECK (Population >= 0);
```

### Ejemplo 2: Año de independencia razonable

```sql
ALTER TABLE country 
ADD CONSTRAINT reasonable_independence 
CHECK (IndepYear BETWEEN 500 AND 2025);
```

### Ejemplo 3: Multiple columnas

```sql
ALTER TABLE country 
ADD CONSTRAINT area_population_consistency 
CHECK (
    (Population > 0 AND SurfaceArea > 0) 
    OR (Population = 0 AND SurfaceArea = 0)  -- Vaticano? Caso especial
);
```

### Ejemplo 4: ENUM simulado con CHECK

```sql
ALTER TABLE country 
ADD CONSTRAINT valid_continent 
CHECK (Continent IN ('Asia', 'Europe', 'Africa', 'North America', 'South America', 'Antarctica', 'Australia'));
```

---

## Verificación de CHECK Existentes

### Consultar todos los CHECK constraints

```sql
SELECT 
    constraint_name,
    constraint_type,
    check_clause
FROM information_schema.check_constraints
WHERE constraint_schema = 'public';
```

### Ver constraints de una tabla específica

```sql
SELECT 
    conname AS constraint_name,
    pg_get_constraintdef(oid) AS definition
FROM pg_constraint 
WHERE conrelid = 'country'::regclass 
AND contype = 'c';  -- 'c' = check constraint
```

---

## Frases Clave del Instructor

> *"Si permiten basura, basura es lo que van a obtener."*

> *"El problema de que sea un número negativo en SurfaceArea: ustedes saben que no van a ver países con superficies negativas."*

> *"Lo ideal sería implementar un constraint especial llamado CHECK."*

> *"El CHECK no es más que una o varias verificaciones sobre un campo o varios campos."*

> *"Cuando hago Ctrl+S, la base de datos impacta y ahí me marca el error."*

> *"Ya aprendimos una cosa nueva: crear un constraint que es una restricción en la columna de nuestra tabla."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Problema** | Base de datos permite valores negativos en SurfaceArea |
| **Solución** | `ADD CHECK (SurfaceArea >= 0)` |
| **Error típico** | CHECK violado por datos existentes → limpiar primero |
| **Mensaje de error** | Indica qué registro y qué constraint falló |
| **Prueba** | Intentar UPDATE/INSERT con valor negativo → debe fallar |
| **CHECK con nombre** | `ADD CONSTRAINT nombre CHECK (condición)` |
| **Próxima clase** | Foreign Keys y relaciones |

---

> **Tip Final del DBA Senior:**
>
> El `CHECK` es infravalorado. Muchos desarrolladores ponen todas las validaciones en el código de la aplicación y olvidan la base de datos. **Error grave.**
>
> **Por qué CHECK es importante:**
> - Otras aplicaciones pueden escribir directamente en la BD (ETLs, scripts, herramientas de admin)
> - Los desarrolladores novatos pueden olvidar validaciones
> - Los datos históricos (cargas masivas) pueden saltarse la lógica de aplicación
>
> **Reglas que uso:**
> 1. **Validaciones de rango** → Siempre CHECK (ej. `age >= 0 AND age <= 150`)
> 2. **Formatos simples** → CHECK con LIKE (ej. `postal_code ~ '^[0-9]{5}$'`)
> 3. **Nulabilidad** → NOT NULL
> 4. **Unicidad** → UNIQUE o PRIMARY KEY
> 5. **Integridad entre tablas** → FOREIGN KEY
> 6. **Reglas de negocio complejas** → TRIGGER o validación en aplicación
>
> **CHECK que uso frecuentemente:**
> ```sql
> -- Fechas coherentes
> CHECK (fecha_inicio <= fecha_fin)
> 
> -- Porcentajes lógicos
> CHECK (porcentaje BETWEEN 0 AND 100)
> 
> -- Campos que se excluyen mutuamente
> CHECK ((campo_a IS NOT NULL) != (campo_b IS NOT NULL))
> ```
>
> **Próxima clase:** Foreign Keys — la pieza que falta para unir todas las tablas con integridad referencial.