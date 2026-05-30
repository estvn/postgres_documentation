# Restricción CHECK con Múltiples Opciones (IN) — Validación de Continentes

**Objetivos:**

- Identificar la necesidad de validar valores en un campo con opciones limitadas
- Utilizar `SELECT DISTINCT` para descubrir valores únicos existentes en una columna
- Implementar un `CHECK` con múltiples condiciones `OR`
- Simplificar múltiples `OR` usando el operador `IN`
- Manejar errores de tipo de dato en CHECK (casteo con `::text`)
- Aplicar el principio "basura entra, basura sale" a campos categóricos

---

## El Problema: Validar el Campo Continente

### Situación actual

En la tabla `country`, el campo `Continent` actualmente permite:

| Valor permitido (intencional) | ¿Está bien? |
|-------------------------------|--------------|
| `Asia` | ✅ Sí |
| `South America` | ⚠️ Debatible (geográficamente es "América") |
| `North America` | ⚠️ Debatible |
| `Oceania` | ✅ Sí |
| `Antarctica` | ✅ Sí |
| `Africa` | ✅ Sí |
| `Europe` | ✅ Sí |

> *"North America no es un continente, ni South America es un continente, ni Central America es un continente. Solo sería América, pero vamos a manejarlo así porque esos valores ya existen."*

### El problema real

```sql
-- Esto debería ser rechazado
UPDATE country SET Continent = 'Africa 2' WHERE Code = 'ABW';
```

**¿Qué pasa actualmente?** La base de datos lo acepta sin problema.

> *"Obviamente no puedo permitir eso en la base de datos. Si permitimos basura, basura es lo que vamos a obtener."*

---

## Descubriendo los Valores Válidos Existentes

### Consulta para ver valores únicos

```sql
SELECT DISTINCT Continent 
FROM country 
ORDER BY Continent;
```

**Resultado:**

| Continent |
|-----------|
| Africa |
| Antarctica |
| Asia |
| Europe |
| North America |
| Oceania |
| South America |

### Análisis

| Valor | ¿Queremos permitirlo? |
|-------|----------------------|
| Africa | ✅ Sí |
| Antarctica | ✅ Sí |
| Asia | ✅ Sí |
| Europe | ✅ Sí |
| North America | ✅ Sí (aunque geográficamente impreciso) |
| Oceania | ✅ Sí |
| South America | ✅ Sí (aunque geográficamente impreciso) |

> *"Estos son mis continentes únicos. No está tan mal la tabla en ese sentido."*

---

## Creando CHECK con Múltiples Condiciones OR

### Primer intento (solo Asia)

```sql
ALTER TABLE country 
ADD CHECK (Continent = 'Asia');
```

**Resultado:** ❌ Error. La tabla ya tiene otros continentes.

### Solución: CHECK con múltiples OR

```sql
ALTER TABLE country 
ADD CHECK (
    Continent = 'Asia' OR 
    Continent = 'South America' OR 
    Continent = 'North America' OR 
    Continent = 'Oceania' OR 
    Continent = 'Antarctica' OR 
    Continent = 'Africa' OR 
    Continent = 'Europa'  -- ¡Cuidado! 'Europe' no 'Europa'
);
```

> *"Voy a envolver todo entre paréntesis y hacer condiciones OR. El query les va a decir si falta algo."*

---

## Simplificando con el Operador IN

### Sintaxis más limpia

```sql
ALTER TABLE country 
ADD CHECK (Continent IN (
    'Asia', 
    'South America', 
    'North America', 
    'Oceania', 
    'Antarctica', 
    'Africa', 
    'Europe'
));
```

### Ventajas de usar IN

| Característica | `OR` | `IN` |
|----------------|------|------|
| **Legibilidad** | ❌ Muy verbosa | ✅ Clara y concisa |
| **Mantenimiento** | ❌ Añadir opciones requiere copiar | ✅ Solo añadir al listado |
| **Probabilidad de error** | ❌ Alta (escribir `Continent = ` muchas veces) | ✅ Baja |

---

## Problema de Tipo de Dato (Casteo)

### Posible error al crear CHECK

```
ERROR: cannot compare text to unknown type
```

### Solución: Casteo explícito

```sql
ALTER TABLE country 
ADD CHECK (Continent::text IN (
    'Asia', 
    'South America', 
    'North America', 
    'Oceania', 
    'Antarctica', 
    'Africa', 
    'Europe'
));
```

> *"En algunos motores de bases de datos, puede que les diga que necesitan castear esto como algún tipo de dato. Pueden usar `::text` para decir que es un texto."*

### ¿Por qué ocurre?

| Situación | Explicación |
|-----------|-------------|
| La columna `Continent` es `VARCHAR` | Ya es texto, debería funcionar |
| Algunas bases de datos son más estrictas | Requieren casteo explícito en CHECK |
| Tipo por defecto de string literal | Puede ser interpretado como `unknown` |

---

## Verificación del CHECK

### Refrescar estructura

Después de ejecutar el comando, refrescar (Ctrl+R / Cmd+R) y verificar:

```sql
-- En la estructura de la tabla, debería aparecer el nuevo CHECK
-- Nombre típico: country_continent_check
```

### Prueba positiva (debe funcionar)

```sql
-- ✅ Actualizar a un valor permitido
UPDATE country SET Continent = 'Europe' WHERE Code = 'NLD';
```

**Resultado:** `UPDATE 1`

### Prueba negativa (debe fallar)

```sql
-- ❌ Actualizar a un valor NO permitido
UPDATE country SET Continent = 'Africa 2' WHERE Code = 'NLD';
```

**Mensaje de error esperado:**
```
ERROR: new row for relation "country" violates check constraint "country_continent_check"
DETAIL: Failing row contains (NLD, Netherlands, Europe?, ...)
```

---

## El Problema Real: Costa Rica y Centroamérica

### Situación geográfica

| País | Continente real | Valor actual en la tabla |
|------|----------------|-------------------------|
| Costa Rica | América (Central America) | North America |

### El dilema

> *"Quiero que el continente de Costa Rica diga 'Central America', pero Central America no es un valor permitido en nuestro CHECK."*

**Objetivo de la tarea:** Modificar el CHECK o los datos para permitir que Costa Rica tenga 'Central America' como continente.

### Dos enfoques posibles

| Enfoque | Acción | Pros | Contras |
|---------|--------|------|---------|
| **Añadir al CHECK** | `ALTER TABLE ... ADD CHECK (Continent IN (..., 'Central America'))` | Mantiene integridad | Acepta un valor geográficamente cuestionable |
| **Cambiar el país a 'South America'** | `UPDATE country SET Continent = 'South America' WHERE Code = 'CRI'` | No modifica CHECK | Geográficamente incorrecto |
| **Cambiar a 'North America'** | (ya lo está) | Consistente con datos existentes | Centroamérica no es Norteamérica |

---

## Tarea del Instructor

> *"Arreglen que Costa Rica o algún país de Centroamérica que hayan escogido, se permita insertar 'Central America' como continente."*

### Pistas para resolver la tarea

1. **Opción A: Modificar el CHECK**
   ```sql
   -- Verificar el CHECK existente
   SELECT conname, pg_get_constraintdef(oid) 
   FROM pg_constraint 
   WHERE conrelid = 'country'::regclass AND contype = 'c';
   
   -- Eliminar CHECK viejo
   ALTER TABLE country DROP CONSTRAINT country_continent_check;
   
   -- Crear CHECK con 'Central America'
   ALTER TABLE country 
   ADD CHECK (Continent IN ('Asia', 'South America', 'North America', 
                            'Oceania', 'Antarctica', 'Africa', 'Europe', 
                            'Central America'));
   ```

2. **Opción B: Actualizar Costa Rica**
   ```sql
   -- Primero asegurar que 'Central America' esté permitido (opción A)
   -- Luego actualizar
   UPDATE country SET Continent = 'Central America' WHERE Code = 'CRI';
   ```

---

## Frases Clave del Instructor

> *"North America no es un continente, ni South America es un continente. Solo sería América, pero vamos a manejarlo así porque esos valores ya existen."*

> *"No puedo permitir basura en la base de datos. Si permitimos basura, basura es lo que vamos a obtener."*

> *"El CHECK con OR se puede hacer, pero es más fácil usar IN."*

> *"En algunos motores, puede que les diga que necesitan castear esto como algún tipo de dato."*

> *"Arreglen esto que Costa Rica se permita insertar 'Central America' como continente."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Problema** | Campo `Continent` acepta cualquier texto (basura) |
| **Solución** | `CHECK (Continent IN ('Asia', 'South America', ...))` |
| **Valores permitidos** | 7 continentes según los datos existentes |
| **Simplificación** | Usar `IN` en lugar de múltiples `OR` |
| **Casteo posible** | `Continent::text` si hay error de tipo |
| **Tarea** | Permitir 'Central America' para Costa Rica |
| **Próxima clase** | Solución de la tarea y Foreign Keys |

---

> **Tip Final del DBA Senior:**
>
> La validación de dominios (valores permitidos) es un caso de uso perfecto para `CHECK`.
>
> **Alternativas para validar valores permitidos:**
> 
> | Método | Cuándo usar |
> |--------|-------------|
> | `CHECK (col IN (...))` | Lista pequeña y estática (ej. continentes, estados civiles) |
> | Tabla de referencia (FK) | Lista grande o que cambia frecuentemente (ej. productos, categorías) |
> | `ENUM` (PostgreSQL) | Lista fija y pequeña (ej. 'active', 'inactive', 'pending') |
>
> **Mi recomendación:** Para continentes, `CHECK` está bien porque son pocos y no cambian. Pero para algo como "categorías de productos", donde un usuario admin puede agregar nuevas, usa una tabla `categories` con `FOREIGN KEY`.
>
> **Sobre el casteo:** El error de casteo es más común de lo que parece. PostgreSQL es generalmente bueno infiriendo tipos, pero en CHECK complejos o al comparar con `SELECT` dentro de `CHECK`, puede pedir casteo explícito. `::text` es tu amigo.
>
> **Próxima clase:** Solución de la tarea de Centroamérica e introducción a `FOREIGN KEY` para relaciones entre tablas.