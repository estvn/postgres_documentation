# Creación de Llaves Primarias (PRIMARY KEY) y Limpieza de Datos Duplicados

**Objetivos:**

- Inspeccionar la estructura de una tabla existente (tipos de datos, nulabilidad)
- Comprender que las llaves son restricciones (constraints) que evitan "basura"
- Identificar y eliminar registros duplicados que impiden crear una PRIMARY KEY
- Utilizar `ALTER TABLE ... ADD PRIMARY KEY` para definir una llave primaria
- Verificar la creación de la llave primaria en la estructura de la tabla

---

## Inspección de la Tabla de Países

### Estructura de la tabla `country`

| Columna | Tipo de dato | ¿Nullable? | Descripción |
|---------|--------------|-----------|-------------|
| `Code` | `CHAR(3)` | NOT NULL | Código de país (ej. 'USA', 'MEX') |
| `IndepYear` | `SMALLINT` | NULL | Año de independencia |
| `Country` | `VARCHAR` | NOT NULL | Nombre del país |
| `Continent` | `VARCHAR` | NOT NULL | Continente |
| `SurfaceArea` | `FLOAT` | NOT NULL | Área en km² |
| `Population` | `INTEGER` | NOT NULL | Población |
| `LifeExpectancy` | `FLOAT` | NULL | Expectativa de vida |
| `GNP` | `FLOAT` | NULL | Producto Nacional Bruto |
| `GNPOld` | `FLOAT` | NULL | GNP anterior |
| `LocalName` | `VARCHAR` | NOT NULL | Nombre local |
| `GovernmentForm` | `VARCHAR` | NOT NULL | Forma de gobierno |
| `HeadOfState` | `VARCHAR` | NULL | Jefe de estado |
| `Capital` | `INTEGER` | NULL | ID de la capital (FK a ciudad) |
| `Code2` | `CHAR(2)` | NOT NULL | Código de 2 letras |

> *"No presten mucha atención a los tipos de datos, solo traten de tomar una visión general."*

---

## Constraints (Restricciones): Evitando Basura

### Filosofía de diseño

> *"Si ustedes permiten cualquier tipo de dato o cualquier información en sus tablas, van a permitir basura. Cuando obtengan información, obtendrán basura."*

| Sin constraints | Con constraints |
|----------------|-----------------|
| Datos inconsistentes | Datos limpios y predecibles |
| NULLs donde no deberían haber | Reglas claras sobre nulabilidad |
| Duplicados no deseados | Unicidad garantizada |
| Relaciones rotas | Integridad referencial |

### Tipos de constraints que hemos visto

| Constraint | Propósito | Ejemplo |
|------------|-----------|---------|
| `PRIMARY KEY` | Identificador único + NOT NULL | `PRIMARY KEY (Code)` |
| `UNIQUE` | Evita duplicados | `UNIQUE (Country)` |
| `NOT NULL` | Impide valores nulos | `Country VARCHAR NOT NULL` |
| `FOREIGN KEY` | Integridad referencial | `REFERENCES city(ID)` |
| `CHECK` | Valores en rango | `CHECK (Population >= 0)` |

> *"Todas estas llaves (primary, super, candidate, foreign, composite) terminan siendo simples constraints. Una restricción."*

---

## Identificando la Posible Llave Primaria

### Exploración inicial

```sql
SELECT * FROM country;
```

**Observación:** La columna `Code` contiene códigos únicos de 3 letras (USA, MEX, CAN, etc.)

| Code | Country |
|------|---------|
| USA | United States |
| MEX | Mexico |
| NLD | Netherlands |
| NLD | Netherlands (duplicado intencional) |

### ¿Cuál debería ser la PK?

| Columna candidata | ¿Sirve como PK? | ¿Por qué? |
|------------------|----------------|-----------|
| `Code` | ✅ Sí | Código único, NOT NULL, identificador natural |
| `Country` | ⚠️ Potencial | Podría ser único, pero es texto más largo |
| `Capital` | ❌ No | Puede ser NULL, no identifica al país |
| ID inventado | ❌ No existe | Podríamos añadirlo, pero no es necesario |

> *"Usualmente el primer campo que se pone es el identificador único de la tabla. Code es la llave primaria."*

---

## El Problema: Datos Duplicados

### Intento fallido de crear PRIMARY KEY

```sql
ALTER TABLE country ADD PRIMARY KEY (Code);
```

**Mensaje de error:**
```
ERROR: could not create unique index "country_pkey"
DETAIL: Key (Code)=(NLD) is duplicated.
```

### ¿Qué significa?

| Error | Explicación |
|-------|-------------|
| `Key (Code)=(NLD) is duplicated` | Hay al menos dos filas con Code = 'NLD' |
| La PK requiere unicidad | No puede haber códigos repetidos |

### Verificar duplicados

```sql
SELECT Code, Country, COUNT(*)
FROM country
GROUP BY Code, Country
HAVING COUNT(*) > 1;
```

**Resultado:**

| Code | Country | count |
|------|---------|-------|
| NLD | Netherlands | 2 |

---

## Eliminando el Registro Duplicado

### Paso 1: Verificar qué eliminar (buena práctica)

```sql
-- Ver el registro duplicado
SELECT * FROM country WHERE Code = 'NLD';
```

**Resultado:**

| Code | Country | IndepYear | ... |
|------|---------|-----------|-----|
| NLD | Netherlands | 1581 | ... |
| NLD | Netherlands | 1581 | ... (con pequeña diferencia) |

> *"Antes de hacer cualquier eliminación, recomendaría hacer primero el SELECT para ver qué se va a eliminar."*

### Paso 2: Identificar el registro exacto

Si hay una columna diferenciadora (ej. `Code2` o `Country` ligeramente distinto):

```sql
-- Si hay un registro con Code2 = 'NA' (intencionalmente erróneo)
SELECT * FROM country WHERE Code = 'NLD' AND Code2 = 'NA';
```

### Paso 3: Eliminar el duplicado

```sql
-- Eliminar específicamente el registro malo
DELETE FROM country WHERE Code = 'NLD' AND Code2 = 'NA';

-- O si solo hay dos y cualquiera sirve
DELETE FROM country WHERE Code = 'NLD' LIMIT 1;  -- (PostgreSQL)
```

**Resultado:** "1 registro afectado"

### Paso 4: Verificar que ya no hay duplicados

```sql
SELECT COUNT(*) FROM country WHERE Code = 'NLD';
-- Resultado: 1
```

---

## Creando la PRIMARY KEY

### Comando correcto después de limpiar

```sql
ALTER TABLE country ADD PRIMARY KEY (Code);
```

**Resultado:** `ALTER TABLE` (sin errores)

### ¿Por qué paréntesis en la columna?

```sql
-- Para una sola columna
ADD PRIMARY KEY (Code)

-- Para llave compuesta (múltiples columnas)
ADD PRIMARY KEY (Code, Country)
```

> *"Puede ser que tengan una llave primaria compuesta de dos campos. Por eso se usan paréntesis, separando con comas las columnas."*

---

## Verificando la PRIMARY KEY

### Opción 1: Ver estructura en Table Plus/pgAdmin

1. Hacer clic derecho en la tabla `country`
2. Seleccionar "Properties" o "Structure"
3. Buscar el indicador de PRIMARY KEY (llave dorada 🔑)

### Opción 2: Refrescar y ver constraints

```sql
-- Ver todas las constraints de la tabla
SELECT 
    constraint_name, 
    constraint_type 
FROM information_schema.table_constraints 
WHERE table_name = 'country';
```

**Resultado esperado:**

| constraint_name | constraint_type |
|----------------|-----------------|
| country_pkey | PRIMARY KEY |

### Opción 3: Intentar insertar un duplicado (prueba)

```sql
-- Esto debería fallar ahora
INSERT INTO country (Code, Country, Continent, SurfaceArea, Population, LocalName, GovernmentForm, Code2)
VALUES ('NLD', 'Netherlands', 'Europe', 41526, 17000000, 'Nederland', 'Constitutional Monarchy', 'NL');
```

**Mensaje de error:**
```
ERROR: duplicate key value violates unique constraint "country_pkey"
DETAIL: Key (Code)=(NLD) already exists.
```

---

## Lo que NO Cambia Visualmente

> *"La llave primaria no afecta la estructura visual de los datos. No van a ver ningún cambio en los datos después de añadir una llave primaria."*

| ¿Qué cambia? | ¿Qué NO cambia? |
|--------------|-----------------|
| Se crea un índice único | Los datos existentes |
| Se añade una constraint | El orden de las filas |
| Se garantiza unicidad futura | La apariencia en SELECT * |

---

## Buenas Prácticas Aprendidas

| Práctica | ¿Por qué? |
|----------|-----------|
| **Verificar con SELECT antes de DELETE** | Saber exactamente qué se va a eliminar |
| **Eliminar duplicados antes de crear PK** | La PK requiere unicidad |
| **Usar ALTER TABLE para añadir constraints** | No requiere recrear la tabla |
| **Probar la PK insertando duplicado** | Confirmar que la restricción funciona |
| **Refresh después de cambios estructurales** | Ver la PK en la interfaz visual |

---

## Frases Clave del Instructor

> *"Si permiten cualquier tipo de dato o información en sus tablas, van a permitir basura. Cuando obtengan información, obtendrán basura."*

> *"Todas estas llaves terminan siendo simples constraints. Una restricción."*

> *"Usualmente el primer campo que se pone es el identificador único de la tabla."*

> *"Antes de hacer cualquier eliminación, recomendaría hacer primero el SELECT para ver qué se va a eliminar."*

> *"La llave primaria no afecta la estructura visual de los datos."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Comando principal** | `ALTER TABLE country ADD PRIMARY KEY (Code)` |
| **Problema encontrado** | Duplicados en columna `Code` (NLD repetido) |
| **Solución** | `DELETE` del registro duplicado |
| **Buena práctica** | `SELECT` antes de `DELETE` para verificar |
| **Constraints** | Restricciones que evitan "basura" en los datos |
| **Verificación** | Intentar insertar duplicado → debe fallar |
| **Próxima clase** | Foreign Keys y relaciones entre tablas |

---

> **Tip Final del DBA Senior:**
>
> Los datos duplicados son el enemigo número uno de las llaves primarias. Este ejemplo con Holanda (NLD) es muy común en bases de datos reales:
>
> **Causas típicas de duplicados:**
> - Importación múltiple del mismo archivo
> - Errores de ingreso manual
> - Migraciones mal ejecutadas
> - Falta de constraints desde el inicio
>
> **Mi procedimiento antes de crear una PK:**
> ```sql
> -- 1. Buscar duplicados
> SELECT columna, COUNT(*) FROM tabla GROUP BY columna HAVING COUNT(*) > 1;
> 
> -- 2. Analizar los duplicados
> SELECT * FROM tabla WHERE columna IN (SELECT columna FROM tabla GROUP BY columna HAVING COUNT(*) > 1);
> 
> -- 3. Decidir cuál eliminar o fusionar
> -- 4. Eliminar con SELECT previo (como enseñó el instructor)
> -- 5. Crear la PK
> ```
>
> **Sobre constraints:** El instructor tiene razón: una base de datos sin constraints es una base de datos en la que no se puede confiar. Empiecen con constraints desde el día 1. Siempre es más fácil relajar una constraint que limpiar años de datos basura.