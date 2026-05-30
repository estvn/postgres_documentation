# Creación de Foreign Keys (Llaves Foráneas) — Relaciones entre Tablas

**Objetivos:**

- Comprender que las Foreign Keys (FK) son constraints que garantizan integridad referencial
- Identificar en qué tabla se debe definir la FK (tabla hija / dependiente)
- Usar `ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY ... REFERENCES`
- Resolver conflictos de datos existentes que impiden crear una FK
- Aprender las opciones de `ON DELETE` (`CASCADE`, `SET NULL`, `RESTRICT`)
- Interpretar la dirección de la relación (muchos a uno, uno a muchos)

---

## El Problema: Tablas sin Relaciones

### Situación actual

Tenemos tres tablas que **deberían** estar relacionadas:

| Tabla | Propósito | Dependencia |
|-------|-----------|-------------|
| `country` | Países | Tabla principal (padre) |
| `city` | Ciudades | Depende de `country` (¿a qué país pertenece?) |
| `countrylanguage` | Idiomas por país | Depende de `country` |

### ¿Qué pasa sin Foreign Keys?

| Problema | Ejemplo de basura |
|----------|------------------|
| Ciudad sin país | `city` con `CountryCode = 'XYZ'` que no existe en `country` |
| Idioma sin país | `countrylanguage` con `CountryCode = 'XYZ'` inexistente |
| País borrado pero ciudades quedan | Huérfanas (nadie sabe a qué país pertenecían) |

> *"No quiero tener ciudades que no pertenecen a ningún país. Eso sería nuevamente basura. Si permito basura, basura es lo que voy a recuperar."*

---

## ¿Dónde se Define la Foreign Key?

### Regla fundamental

La **Foreign Key se define en la tabla hija (dependiente)**.

| Relación | Tabla padre (1) | Tabla hija (N) | FK va en... |
|----------|----------------|----------------|-------------|
| country → city | `country` | `city` | `city` (tiene `CountryCode`) |
| country → countrylanguage | `country` | `countrylanguage` | `countrylanguage` (tiene `CountryCode`) |

### Representación visual

```
┌─────────────────┐                    ┌─────────────────┐
│    country      │                    │      city       │
├─────────────────┤                    ├─────────────────┤
│ Code (PK) ◄─────┼─────────────────────┤ CountryCode (FK)│
│ Name            │        1:N         │ Name            │
│ Continent       │                    │ District        │
└─────────────────┘                    │ Population      │
                                        └─────────────────┘
```

> *"La llave foránea se define en City porque aquí tenemos el CountryCode, el campo que hace dependiente mi tabla de Ciudad con el Country."*

---

## Sintaxis para Crear Foreign Key

### Comando completo

```sql
ALTER TABLE tabla_hija 
ADD CONSTRAINT nombre_constraint 
FOREIGN KEY (columna_fk) 
REFERENCES tabla_padre (columna_pk);
```

### Ejemplo: Relación city → country

```sql
ALTER TABLE city 
ADD CONSTRAINT fk_city_country 
FOREIGN KEY (CountryCode) 
REFERENCES country (Code);
```

### Desglose del comando

| Componente | Valor en el ejemplo | Explicación |
|------------|-------------------|-------------|
| `ALTER TABLE` | `city` | Tabla donde se añade la FK |
| `ADD CONSTRAINT` | `fk_city_country` | Nombre del constraint (único) |
| `FOREIGN KEY` | `(CountryCode)` | Columna(s) en tabla hija |
| `REFERENCES` | `country (Code)` | Tabla padre y su columna PK |

---

## Nomenclatura para Foreign Keys

### Recomendaciones

| Estilo | Ejemplo | Ventaja |
|--------|---------|---------|
| `fk_tablahija_tablapadre` | `fk_city_country` | Clara, muestra dirección |
| `fk_nombrecolumna` | `fk_countrycode` | Simple pero menos informativa |
| `fk_tablahija_columna` | `fk_city_countrycode` | Equilibrio |

> *"A mí me gusta poner 'FK' al inicio para saber rápidamente que es una foreign key."*

---

## El Problema Real: Datos Huérfanos Existentes

### Intento fallido

```sql
ALTER TABLE city 
ADD CONSTRAINT fk_city_country 
FOREIGN KEY (CountryCode) 
REFERENCES country (Code);
```

**Mensaje de error:**
```
ERROR: insert or update on table "city" violates foreign key constraint "fk_city_country"
DETAIL: Key (CountryCode)=(AFG) is not present in table "country".
```

### ¿Qué significa?

| Componente del error | Explicación |
|---------------------|-------------|
| `(AFG) is not present` | Hay ciudades con `CountryCode = 'AFG'` (Afghanistán) |
| Pero `AFG` no existe en `country` | La tabla `country` no tiene registro para ese código |
| La FK no puede crearse | Existirían huérfanos inmediatamente |

### Verificar los datos problemáticos

```sql
-- Ciudades sin país correspondiente
SELECT DISTINCT CountryCode 
FROM city 
WHERE CountryCode NOT IN (SELECT Code FROM country);
```

**Resultado:**

| CountryCode |
|-------------|
| AFG |
| (posiblemente otros) |

---

## Resolviendo el Conflicto: Dos Estrategias

### Estrategia 1: Crear el país faltante

```sql
-- Insertar Afghanistan en la tabla country
INSERT INTO country (Code, Name, Continent, SurfaceArea, Population, LocalName, GovernmentForm, Code2)
VALUES ('AFG', 'Afghanistan', 'Asia', 652860, 28400000, 'Afghanistan', 'Islamic Emirate', 'AF');
```

**Ventaja:** Preservamos los datos existentes (las ciudades de Afghanistan no se pierden).

### Estrategia 2: Eliminar las ciudades huérfanas

```sql
-- Eliminar ciudades que no tienen país
DELETE FROM city 
WHERE CountryCode NOT IN (SELECT Code FROM country);
```

**Ventaja:** Limpia datos basura.

**Desventaja:** Pérdida de información.

### ¿Cuál elegir?

| Situación | Estrategia recomendada |
|-----------|----------------------|
| Los datos huérfanos son válidos pero el país falta | Crear el país |
| Los datos huérfanos son errores | Eliminar las ciudades |
| No estás seguro | Consultar con quien conoce los datos |

> *"En mi caso, les voy a pedir que creemos Afghanistan porque yo les dejé el query en el material adjunto."*

---

## Opciones de ON DELETE (Comportamiento al borrar el padre)

### Sintaxis completa con ON DELETE

```sql
ALTER TABLE city 
ADD CONSTRAINT fk_city_country 
FOREIGN KEY (CountryCode) 
REFERENCES country (Code)
ON DELETE CASCADE;  -- ← Opcional
```

### Opciones disponibles

| Opción | Comportamiento al borrar un país | Uso típico |
|--------|----------------------------------|------------|
| `ON DELETE RESTRICT` (por defecto) | ❌ Error: no se puede borrar si hay ciudades | Seguridad, evitar borrados accidentales |
| `ON DELETE CASCADE` | ✅ Borra también todas las ciudades del país | Datos que no tienen sentido sin el padre |
| `ON DELETE SET NULL` | Establece `CountryCode = NULL` | Cuando la ciudad puede existir sin país (raro) |
| `ON DELETE SET DEFAULT` | Establece valor por defecto | Casos específicos |

### Advertencia sobre CASCADE

> *"ON DELETE CASCADE es técnicamente volátil. Háganle uso de ese poder con mucho cuidado."*

**Ejemplo de peligro:**
```sql
-- Esto borraría un país Y TODAS SUS CIUDADES
DELETE FROM country WHERE Code = 'USA';
-- Si había 10,000 ciudades en USA, todas desaparecen
```

---

## Verificación de la Foreign Key Creada

### En Table Plus / pgAdmin

1. Refrescar estructura de la tabla `city` (`Ctrl+R`)
2. Buscar en sección "Constraints" o "Foreign Keys"

| Constraint name | Type | Columns | References |
|----------------|------|---------|------------|
| fk_city_country | FOREIGN KEY | CountryCode | country(Code) |

### Consulta SQL para ver FK

```sql
SELECT
    conname AS constraint_name,
    conrelid::regclass AS table_name,
    pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE contype = 'f'  -- 'f' = foreign key
  AND conrelid = 'city'::regclass;
```

---

## Relación city → country: ¿Uno a Muchos o Muchos a Uno?

### La respuesta correcta: Ambos (depende de la dirección)

| Desde la perspectiva | Tipo de relación |
|---------------------|------------------|
| `country` → `city` | **Uno a muchos** (un país tiene muchas ciudades) |
| `city` → `country` | **Muchos a uno** (muchas ciudades pertenecen a un país) |

> *"La base de datos es suficientemente inteligente para saber esto porque sabe que la llave primaria en country es única. La relación va a ser de muchos a uno."*

### Representación

```
        1:N (uno a muchos)
country ─────────────────► city

        N:1 (muchos a uno)
city ────────────────────► country
```

---

## Creación de la Segunda FK: countrylanguage → country

### Ejercicio similar para practicar

```sql
ALTER TABLE countrylanguage 
ADD CONSTRAINT fk_countrylanguage_country 
FOREIGN KEY (CountryCode) 
REFERENCES country (Code);
```

**Posible problema:** ¿Existen idiomas con `CountryCode` que no estén en `country`?

```sql
-- Verificar
SELECT DISTINCT CountryCode 
FROM countrylanguage 
WHERE CountryCode NOT IN (SELECT Code FROM country);
```

---

## Resumen de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Comando principal** | `ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY ... REFERENCES` |
| **FK se define en** | Tabla hija (dependiente) |
| **Relación creada** | `city.CountryCode` → `country.Code` |
| **Problema encontrado** | Registros huérfanos (AFG) |
| **Solución aplicada** | Crear país faltante (Afghanistan) |
| **ON DELETE** | Por defecto `RESTRICT` (evita borrar padre con hijos) |
| **Próxima clase** | Verificar relaciones y consultas con JOIN |

---

> **Tip Final del DBA Senior:**
>
> Las Foreign Keys son el **pegamento** que mantiene una base de datos relacional consistente. Sin ellas, tienes tablas sueltas, no una base de datos relacional.
>
> **Mi checklist antes de crear FK:**
> 1. ¿La columna FK tiene el MISMO tipo de dato que la PK referenciada?
> 2. ¿Existen valores huérfanos en la tabla hija? (verificar con `NOT IN` o `LEFT JOIN ... WHERE ... IS NULL`)
> 3. ¿Qué debe pasar cuando se borra el padre? (`CASCADE`, `RESTRICT`, `SET NULL`)
> 4. ¿El nombre del constraint es descriptivo?
>
> **Sobre `ON DELETE CASCADE`:** Úsalo solo cuando la relación es de **composición** (el hijo no tiene sentido sin el padre). Ejemplo: `order_items` sin `order` no tiene sentido → `CASCADE`. `city` sin `country`? Tal vez la ciudad sigue existiendo aunque borres el país de la tabla (es solo una referencia). En el caso de `city`, yo usaría `ON DELETE RESTRICT`.
>
> **Próxima clase:** Veremos `JOIN` para consultar datos de múltiples tablas relacionadas. Ahí es donde las FK muestran todo su poder.