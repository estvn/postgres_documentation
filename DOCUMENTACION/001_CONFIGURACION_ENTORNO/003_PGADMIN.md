# Conexión a PostgreSQL con pgAdmin (Alternativa Gratuita)

**Objetivos:**

- Conectar pgAdmin a PostgreSQL corriendo en Docker
- Comprender por qué `localhost` no funciona desde pgAdmin (redes de Docker)
- Identificar el nombre correcto del contenedor (`myDB`) como host de conexión
- Crear una tabla `users` usando la interfaz visual de pgAdmin
- Insertar registros manualmente y ejecutar consultas SQL básicas
- Comparar pgAdmin vs Table Plus para decidir herramienta preferida

---

## Reinicio Rápido del Entorno (Opcional)

Si en sesiones anteriores se modificaron puertos o configuraciones:

```bash
# Navegar a la carpeta del proyecto
cd ruta/a/SQL

# Detener contenedores
docker compose down

# Levantar nuevamente con la configuración actual
docker compose up -d
```

> **Nota sobre persistencia:** Al borrar contenedores pero NO la carpeta `postgres_data`, la tabla `usuarios` creada anteriormente sigue existiendo. Los volúmenes preservan los datos.

---

## pgAdmin: Acceso y Primer Login

### Abrir pgAdmin en el navegador

| Puerto por defecto | URL |
|-------------------|-----|
| 8080 | `http://localhost:8080` |

### Credenciales de pgAdmin (NO son las de la base de datos)

| Campo | Valor |
|-------|-------|
| **Email** | `alumno@algo.com` |
| **Contraseña** | `123456` |

> **Importante del DBA:** Estas credenciales son para la aplicación pgAdmin, NO para PostgreSQL. Muchos estudiantes se confunden al principio. Piénsenlo como el usuario de Windows vs el usuario de una aplicación específica.

### Idioma recomendado

El instructor recomienda **usar pgAdmin en inglés** aunque sea incómodo al principio.

| Razón | Explicación |
|-------|-------------|
| **Terminología estándar** | La documentación, foros (Stack Overflow) y comunidades usan inglés |
| **Conceptos universales** | `trigger`, `procedure`, `schema`, `view` se buscan mejor en inglés |
| **Empleabilidad** | En trabajos, las interfaces y equipos suelen usar inglés técnico |

---

## El Problema Crucial: ¿Por qué no funciona `localhost`?

### Escenario típico

El estudiante intenta conectar pgAdmin con:
- Host: `localhost`
- Puerto: `5432`
- Usuario: `alumno`

**Resultado:** Falla la conexión.

### Explicación (Conceptual)

```
┌─────────────────────────────────────────────────────────┐
│  SU COMPUTADORA (HOST)                                  │
│  ┌──────────────┐     ┌──────────────────────────────┐ │
│  │  Navegador   │────▶│  pgAdmin (contenedor)        │ │
│  │  localhost:  │     │  Puerto 80 expuesto          │ │
│  │  8080        │     │                              │ │
│  └──────────────┘     │  ¿Cómo ve a PostgreSQL?      │ │
│                       │  NO puede usar "localhost"   │ │
│                       │  porque localhost es SÍ MISMO│ │
│                       │  contenedor, no el host      │ │
│                       └──────────────┬───────────────┘ │
│                                      │                   │
│                              ┌───────▼───────┐           │
│                              │  PostgreSQL   │           │
│                              │  (contenedor) │           │
│                              │  nombre: myDB │           │
│                              └───────────────┘           │
└─────────────────────────────────────────────────────────┘
```

**Regla de oro:** Cuando un contenedor (pgAdmin) quiere conectarse a otro contenedor (PostgreSQL) en la misma red de Docker, debe usar el **nombre del servicio/contenedor**, no `localhost`.

### Configuración correcta en pgAdmin

| Campo | Valor | Explicación |
|-------|-------|-------------|
| **Host name/address** | `myDB` | Nombre del contenedor de PostgreSQL |
| **Port** | `5432` | Puerto interno del contenedor |
| **Maintenance database** | `course_db` | Base de datos por defecto |
| **Username** | `alumno` | Usuario creado en Docker Compose |
| **Password** | `123456` | Contraseña configurada |

> **Tip PostgreSQL (DBA Senior):** En Docker Compose, los nombres de servicio (`myDB`, `pgadmin`) se convierten en nombres DNS dentro de la red virtual de Docker. Esto es idéntico a cómo funcionan los servicios en Kubernetes o en arquitecturas de microservicios. Aprender esto ahora les servirá para entornos más avanzados.

---

## Creando la Tabla `users` en pgAdmin

### Paso 1: Navegar a la base de datos

```
Servers (creado por usted)
└── curso-db (nombre que le dieron)
    └── Databases
        └── course_db
            └── Schemas
                └── public
                    └── Tables
```

### Paso 2: Crear tabla vía interfaz visual

1. **Hacer clic derecho** en `Tables` → `Create` → `Table...`
2. **Nombre de la tabla:** `users`
3. **Ir a pestaña `Columns`** para definir columnas

### Columnas a crear

| Nombre columna | Tipo de dato | Propiedades |
|----------------|--------------|-------------|
| `id` | `integer` | Primary key (marcar checkbox) |
| `name` | `character varying` (varchar) | Sin precisión por ahora |

> **Nota sobre el tipo `varchar`:** En PostgreSQL, `character varying` es el nombre formal, pero `varchar` funciona como alias. Ambos son aceptados.

### Paso 3: Guardar

Hacer clic en `Save` → la tabla aparece en la lista de `Tables`

### Paso 4: Refresh si no aparece

- Presionar `F5` (recargar)
- O hacer clic derecho en `Tables` → `Refresh`

---

## Insertando Datos en pgAdmin

### Método 1: Interfaz visual (para principiantes)

1. Hacer clic derecho en la tabla `users` → `View/Edit Data` → `All Rows`
2. En la ventana que aparece, usar los botones:
   - **Agregar fila** (icono de `+` o "Add new row")
   - Escribir nombre (ej: `Fernando`, `Melisa`)
   - Hacer clic en **Save Changes** (icono de diskette o `F6`)

### Método 2: Editor SQL (recomendado para aprendizaje)

1. Hacer clic derecho en `course_db` → `Query Tool`
2. Escribir la consulta:

```sql
-- Insertar registros
INSERT INTO users (name) VALUES ('Fernando');
INSERT INTO users (name) VALUES ('Melisa');

-- Verificar
SELECT * FROM users;
```

3. Ejecutar con `F5` (o botón de play)

---

## Auto-commit en pgAdmin: Diferencia Clave con Table Plus

| Herramienta | Comportamiento por defecto | Visualización |
|-------------|---------------------------|---------------|
| **Table Plus** | Modo borrador (requiere `Ctrl+S` explícito) | Texto en color diferente |
| **pgAdmin** | Auto-commit activado por defecto | Cambios inmediatos |

> **Advertencia del DBA:** En pgAdmin, si hacen un `DELETE` sin `WHERE`, ¡se borra toda la tabla inmediatamente! No hay "modo borrador" por defecto. Para activar transacciones explícitas en pgAdmin:
> ```sql
> BEGIN;
> DELETE FROM users;  -- Pueden hacer ROLLBACK si se equivocan
> ROLLBACK;  -- o COMMIT;
> ```

### Botón "Save Changes" en pgAdmin

Cuando insertan desde la interfaz visual, deben hacer clic en **Save Changes** (icono de diskette). Eso equivale a un `COMMIT` explícito.

---

## Comparativa: Table Plus vs pgAdmin

| Aspecto | Table Plus | pgAdmin |
|---------|-----------|---------|
| **Costo** | Trial (eventual pago) | Completamente gratuito |
| **Peso/Rendimiento** | Ligero, rápido | Más pesado, consume más recursos |
| **Complejidad visual** | Simple, menos opciones | Abrumador al inicio (muchos objetos) |
| **Auto completado SQL** | Excelente | Adecuado |
| **Multi-motor** | Sí (MySQL, SQL Server, etc.) | Solo PostgreSQL |
| **Modo borrador (commit explícito)** | Sí (por defecto) | No (auto-commit por defecto) |
| **Estándar en empresas** | Bajo (herramienta de nicho) | Alto (es la oficial de PostgreSQL) |

**Recomendación del instructor:** 
- Usar **Table Plus** para aprender (menos distracciones)
- Saber usar **pgAdmin** para el mundo real (gratuito, estándar)

---

## Consulta de Verificación

Para confirmar que todo funciona:

```sql
-- Ver estructura de la tabla
\d users

-- Ver datos
SELECT * FROM users;
```

Resultado esperado:

| id | name |
|----|------|
| 1 | Fernando |
| 2 | Melisa |

> **Nota sobre el `id`:** Si no configuraron la columna como `SERIAL` o `BIGSERIAL`, PostgreSQL no autogenerará el `id` automáticamente. En próxima sesiones se cubrirán **secuencias** y **auto-incremento** en detalle.

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Temas clave** | Conexión entre contenedores Docker, pgAdmin, creación visual de tablas, auto-commit |
| **Host para pgAdmin** | `myDB` (nombre del contenedor PostgreSQL, NO `localhost`) |
| **Tabla creada** | `users` (id integer PK, name varchar) |
| **Registros insertados** | Fernando, Melisa |
| **Atajo ejecutar SQL** | `F5` en pgAdmin |
| **Idioma recomendado** | Inglés (para pgAdmin y terminología) |
| **Próximo tema** | Tipos de datos, llaves y secuencias |

---

> **Tip Final del DBA Senior:** La confusión entre `localhost` y el nombre del contenedor es el error #1 al usar pgAdmin con Docker. Anoten en un post-it: **"pgAdmin → host = myDB"** y péguenlo en el monitor hasta que se vuelva automático.

> **Para producción:** En entornos reales, nunca exponen pgAdmin a internet. Se usa VPN o túneles SSH. Nunca usen credenciales débiles como `alumno`/`123456` en ningún servicio accesible desde fuera de su máquina local.