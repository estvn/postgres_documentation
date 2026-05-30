# Foreign Keys en countrylanguage y Gestión de Integridad Referencial

**Objetivos:**

- Aplicar la creación de Foreign Keys a la tabla `countrylanguage`
- Utilizar tanto el método manual (SQL) como el método visual (interfaz)
- Comprender las opciones `ON DELETE` y `ON UPDATE` (NO ACTION, CASCADE)
- Verificar cómo las FK previenen eliminaciones que romperían la integridad
- Explorar las funcionalidades visuales que ofrecen los clientes SQL (Table Plus, pgAdmin)

---

## Creación de Foreign Key en countrylanguage

### La tarea

> *"Hagan la parte de CountryLanguage. Es el mismo query del anterior. Tienen que analizar la tabla, ver cómo hacerlo. No es muy complicado."*

### Solución manual (SQL)

```sql
ALTER TABLE countrylanguage 
ADD CONSTRAINT fk_countrylanguage_country 
FOREIGN KEY (CountryCode) 
REFERENCES country (Code);
```

### Desglose

| Componente | Valor | Explicación |
|------------|-------|-------------|
| `ALTER TABLE` | `countrylanguage` | Tabla donde se añade la FK |
| `ADD CONSTRAINT` | `fk_countrylanguage_country` | Nombre descriptivo |
| `FOREIGN KEY` | `(CountryCode)` | Columna en countrylanguage |
| `REFERENCES` | `country (Code)` | Tabla padre y su PK |

> *"Realmente el CountryCode es lo que necesito para hacer la relación."*

---

## Método Visual (Table Plus)

### Paso a paso

1. **Abrir estructura de la tabla** `countrylanguage`
2. **Seleccionar la columna** `CountryCode`
3. **Buscar opción** "Create Foreign Key" o similar
4. **Configurar la relación:**

| Campo | Valor |
|-------|-------|
| **Referenced table** | `country` |
| **Referenced column** | `Code` |
| **Foreign key name** | (autogenerado o personalizado) |

5. **Configurar `ON DELETE` y `ON UPDATE`** (por ahora: `NO ACTION`)
6. **Guardar** (`Ctrl+S` / `Cmd+S`)

### Beneficio visual

> *"Si ustedes hacen clic derecho y ven la data, ahora en el CountryCode tiene una flechita. Si hacen clic, les lleva a la relación y les dice qué país es."*

**Funcionalidad:** Table Plus/pgAdmin genera automáticamente consultas de JOIN al hacer clic en esas flechas.

---

## Opciones ON DELETE y ON UPDATE

### Sintaxis completa

```sql
ALTER TABLE countrylanguage 
ADD CONSTRAINT fk_countrylanguage_country 
FOREIGN KEY (CountryCode) 
REFERENCES country (Code)
ON DELETE [acción]
ON UPDATE [acción];
```

### Acciones disponibles

| Acción | `ON DELETE` (borran país) | `ON UPDATE` (cambia Code) |
|--------|--------------------------|--------------------------|
| `NO ACTION` (por defecto) | ❌ Error si hay idiomas | ❌ Error si hay idiomas |
| `RESTRICT` | ❌ Error (similar a NO ACTION) | ❌ Error |
| `CASCADE` | ✅ Borra también los idiomas | ✅ Actualiza CountryCode en cascada |
| `SET NULL` | Establece `CountryCode = NULL` | Establece `CountryCode = NULL` |
| `SET DEFAULT` | Establece valor por defecto | Establece valor por defecto |

### Recomendación del instructor

> *"En lo personal, prefiero poner NO ACTION a menos de que esté totalmente seguro de que CASCADE es la opción recomendada."*

---

## Integridad Referencial en Acción

### Intento de eliminar un país con dependencias

```sql
-- Intentar eliminar Afghanistan
DELETE FROM country WHERE Code = 'AFG';
```

**Mensaje de error (esperado):**
```
ERROR: update or delete on table "country" violates foreign key constraint 
"fk_city_country" on table "city"
DETAIL: Key (Code)=(AFG) is still referenced from table "city".
```

### ¿Qué significa este error?

| Componente | Explicación |
|------------|-------------|
| `violates foreign key constraint` | La FK impide la eliminación |
| `is still referenced from table "city"` | Hay ciudades con `CountryCode = 'AFG'` |
| `countrylanguage` también referenciaría | Si hay idiomas, también bloquearía |

> *"Si por alguna razón quiero eliminar Afghanistan, me va a decir que no se puede hacer porque viola la foreign key en la tabla de city. Afghanistan todavía tiene referencia con la tabla de city."*

---

## Jerarquía de Tablas y FK

### Nuestras relaciones actuales

```
                    ┌─────────────────┐
                    │    country      │
                    │  (Code = PK)    │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              │ 1:N          │ 1:N          │
              ▼              ▼              ▼
    ┌─────────────────┐  ┌─────────────────┐
    │      city       │  │ countrylanguage │
    │ (CountryCode FK)│  │ (CountryCode FK)│
    └─────────────────┘  └─────────────────┘
```

### ¿Qué tablas dependen de country?

| Tabla hija | Columna FK | ¿Bloquea DELETE de country? |
|------------|-----------|---------------------------|
| `city` | `CountryCode` | ✅ Sí (si hay ciudades) |
| `countrylanguage` | `CountryCode` | ✅ Sí (si hay idiomas) |

### Para eliminar un país (sin CASCADE)

1. Primero eliminar todas sus ciudades
2. Primero eliminar todos sus idiomas
3. Luego eliminar el país

```sql
-- Orden correcto (de hijos a padre)
DELETE FROM city WHERE CountryCode = 'AFG';
DELETE FROM countrylanguage WHERE CountryCode = 'AFG';
DELETE FROM country WHERE Code = 'AFG';
```

---

## Verificación de FK Existentes

### Consultar todas las FK de la base de datos

```sql
SELECT
    tc.constraint_name,
    tc.table_name AS table_from,
    kcu.column_name AS fk_column,
    ccu.table_name AS table_to,
    ccu.column_name AS pk_column
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu 
    ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage ccu 
    ON ccu.constraint_name = tc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY'
ORDER BY tc.table_name;
```

### Resultado esperado

| constraint_name | table_from | fk_column | table_to | pk_column |
|----------------|------------|-----------|----------|-----------|
| fk_city_country | city | CountryCode | country | Code |
| fk_countrylanguage_country | countrylanguage | CountryCode | country | Code |

---

## Resumen de Métodos: Manual vs Visual

| Aspecto | Método manual (SQL) | Método visual (GUI) |
|---------|--------------------|--------------------|
| **Control** | Total (sabes exactamente qué haces) | Limitado a opciones de la herramienta |
| **Velocidad** | Más lento (escribir código) | Más rápido (clics) |
| **Reproducibilidad** | ✅ Script versionable en Git | ❌ Difícil de versionar |
| **Curva de aprendizaje** | Más empinada | Más amigable |
| **Recomendación** | Para entornos productivos | Para exploración/desarrollo |

> *"Les doy la opción de que si quieren lo pueden hacer manualmente o con el gestor visual. Aprendan cómo hacerlo con la herramienta que tienen a su disposición."*

---

## Frases Clave del Instructor

> *"Realmente el CountryCode es lo que necesito para hacer la relación."*

> *"Table Plus tiene algo bonito: si hacen clic en la flechita, les hace la relación por ustedes, les hace los queries."*

> *"En lo personal, prefiero NO ACTION a menos de que esté totalmente seguro de que CASCADE es la opción recomendada."*

> *"Si por alguna razón quiero eliminar Afghanistan, me va a decir que no se puede hacer porque viola la foreign key en la tabla de city."*

> *"Lo que nosotros queremos hacer con estas llaves foráneas es poder mantener la integridad referencial."*

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Nueva FK** | `countrylanguage.CountryCode` → `country.Code` |
| **Método manual** | `ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY ... REFERENCES` |
| **Método visual** | Seleccionar columna → Create Foreign Key → Configurar relación |
| **ON DELETE NO ACTION** | Previene eliminación del padre si hay hijos (por defecto) |
| **ON DELETE CASCADE** | Borra también los hijos (peligroso, usar con cuidado) |
| **Integridad referencial** | Garantiza que no hay referencias huérfanas |
| **Próxima clase** | `ON DELETE CASCADE` en detalle y cómo afecta las relaciones |

---

> **Tip Final del DBA Senior:**
>
> La integridad referencial es uno de los beneficios más importantes de usar una base de datos relacional. Las FK son la implementación de ese beneficio.
>
> **Mi política personal sobre `ON DELETE`:**
>
> | Tipo de relación | `ON DELETE` que uso |
> |------------------|--------------------|
> | Composición (order → order_items) | `CASCADE` (ítems no tienen sentido sin orden) |
> | Referencia débil (city → country) | `RESTRICT` (la ciudad existe aunque borres el país de la tabla) |
> | Referencia opcional | `SET NULL` (si el hijo puede existir sin padre) |
>
> **Para `countrylanguage`:** Usaría `RESTRICT` o `NO ACTION`. Un idioma no deja de ser hablado en un país solo porque borres el registro de la tabla `country`.
>
> **Dato importante:** En PostgreSQL, `NO ACTION` y `RESTRICT` son casi iguales. La diferencia técnica es cuándo se evalúa la restricción (inmediata vs al final de la transacción). Para la práctica diaria, son equivalentes.
>
> **Próxima clase:** Veremos `ON DELETE CASCADE` en acción con ejemplos prácticos y cómo afecta las consultas. También empezaremos con `JOIN` para consultar datos de múltiples tablas relacionadas.