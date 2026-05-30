
# Levantando PostgreSQL y pgAdmin con Docker Compose

**Objetivos:**

- Crear y estructurar una carpeta de trabajo para el proyecto
- Comprender el propósito y la estructura de un archivo `docker-compose.yml`
- Ejecutar contenedores PostgreSQL y pgAdmin usando Docker Compose
- Verificar que los contenedores estén corriendo correctamente
- Aprender a detener y modificar la configuración de puertos

---

## Estructura Inicial del Proyecto

### Paso 1: Crear la carpeta de trabajo

```bash
# Crear una carpeta (puede llamarse "SQL" o cualquier nombre deseado)
mkdir SQL
cd SQL
```

### Paso 2: Descargar y colocar el archivo de configuración

El instructor proporciona un archivo llamado **`docker-compose.yml`** en el material adjunto. Este archivo debe:

1. Descargarse y descomprimirse (si viene comprimido)
2. Colocarse dentro de la carpeta `SQL`
3. Abrirse con Visual Studio Code

> **Estructura final esperada:**
> ```
> SQL/
> └── docker-compose.yml
> ```

---

## Explicación del Archivo docker-compose.yml

> **Nota del DBA Senior:** No necesitas saber Docker a profundidad para este curso. El instructor explica lo esencial. En PostgreSQL en producción, rara vez usamos Docker Compose (preferimos Kubernetes o servicios administrados como RDS, Cloud SQL), pero para desarrollo y aprendizaje es perfecto.

### Servicio 1: PostgreSQL (myDB)

| Configuración | Valor | Explicación |
|---------------|-------|-------------|
| **Nombre del contenedor** | `myDB` | Identificador del contenedor |
| **Imagen** | `postgres:15.3` | Versión específica de PostgreSQL |
| **restart** | `always` | Reinicia automáticamente al encender la PC o Docker |
| **Puerto** | `5432:5432` | Puerto host → puerto contenedor (estándar de PostgreSQL) |
| **Usuario** | `alumno` | Variable de entorno `POSTGRES_USER` |
| **Contraseña** | `123456` | Variable de entorno `POSTGRES_PASSWORD` |
| **Base de datos por defecto** | `course_db` | Variable de entorno `POSTGRES_DB` |
| **Volumen** | `./postgres_data:/var/lib/postgresql/data` | Persistencia de datos en el host |

> **Tip PostgreSQL (DBA Senior):** El puerto 5432 es el estándar para PostgreSQL desde hace décadas. Si ven otro puerto (5433, 5434), es porque alguien ya está usando el 5432. En mi carrera, he visto empresas usar puertos alternativos por seguridad por oscuridad, pero no lo recomiendo — es una falsa sensación de seguridad.

### Servicio 2: pgAdmin (pgadmin)

| Configuración | Valor | Explicación |
|---------------|-------|-------------|
| **Nombre del servicio** | `pgadmin` | No confundir con el nombre del contenedor |
| **Imagen** | `dpage/pgadmin4:latest` | Última versión estable |
| **restart** | `always` | Reinicio automático |
| **depends_on** | `- myDB` | Espera a que PostgreSQL esté listo |
| **Puerto** | `8080:80` | Puerto host 8080 → puerto interno 80 (web) |
| **Email por defecto** | `alumno@algo.com` | Variable `PGADMIN_DEFAULT_EMAIL` |
| **Contraseña** | `123456` | Variable `PGADMIN_DEFAULT_PASSWORD` |
| **Volúmenes** | `./pgadmin_data:/var/lib/pgadmin` | Persistencia de queries y configuraciones |

---

## Ventajas de Usar Volúmenes

| Volumen | Propósito |
|---------|------------|
| `./postgres_data` | Almacena físicamente los datos de la base de datos en el host |
| `./pgadmin_data` | Guarda queries guardadas, conexiones y preferencias de pgAdmin |

> **Importante:** Si se borra la carpeta `postgres_data`, se pierde **toda** la información de la base de datos. Si solo se borra el contenedor (sin eliminar el volumen), los datos persisten.

---

## Comandos Esenciales de Docker Compose

### Verificar que Docker está funcionando

```bash
docker --version
```

### Levantar los contenedores (en segundo plano)

```bash
docker compose up -d
```

| Parámetro | Significado |
|-----------|-------------|
| `up` | Levanta los contenedores definidos en el compose |
| `-d` | Detached mode — libera la terminal |

### Detener los contenedores

```bash
docker compose down
```

### Verificar el estado en Docker Desktop

Al abrir Docker Desktop, deberían ver:

| Contenedor | Puerto | Estado |
|------------|--------|--------|
| `myDB` | 5432 | Running |
| `pgadmin` | 8080 (o 80) | Running |

---

## Solución de Problemas: Conflictos de Puertos

### Problema: Puerto 80 ya está ocupado

**Síntoma:** Docker no puede levantar pgadmin porque el puerto 80 está en uso (por ejemplo, por Apache, IIS, o Teams).

**Solución:** Cambiar el puerto en el archivo `docker-compose.yml`:

```yaml
# Antes
ports:
  - "8080:80"

# Después (cambiar a otro puerto, ej: 8081)
ports:
  - "8081:80"
```

**Procedimiento completo:**

1. Editar `docker-compose.yml`
2. Guardar los cambios
3. Ejecutar `docker compose down`
4. Ejecutar `docker compose up -d`

### Verificar que el cambio funcionó

En Docker Desktop, ahora deberían ver:
- Puerto `8081` (o el elegido) para pgadmin
- Acceso vía `http://localhost:8081`

---

## Archivos Generados Automáticamente

Al levantar los contenedores por primera vez, Docker crea estas carpetas en el proyecto:

```
SQL/
├── docker-compose.yml
├── postgres_data/      ← Datos de PostgreSQL (no seguir en Git)
└── pgadmin_data/       ← Configuraciones de pgAdmin (no seguir en Git)
```

> **Para desarrollo:** No se debe hacer seguimiento de estas carpetas en Git. Si usan Git, agreguen a `.gitignore`:
> ```
> postgres_data/
> pgadmin_data/
> ```

---

## Verificación Rápida

### Acceder a pgAdmin

1. Abrir navegador web
2. Ir a `http://localhost:8080` (o el puerto configurado)
3. Usar credenciales: `alumno@algo.com` / `123456`

### Verificar PostgreSQL

Aunque aún no hay conexión visual, el servicio está corriendo en el puerto 5432 del host.

> **Próximo paso:** El instructor enseñará a conectarse a la base de datos desde pgAdmin y Table Plus.

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Temas clave** | Docker Compose, pgAdmin, persistencia con volúmenes, resolución de conflictos de puertos |
| **Comando principal** | `docker compose up -d` |
| **Configuración PostgreSQL** | Puerto 5432, usuario `alumno`, contraseña `123456`, base `course_db` |
| **Configuración pgAdmin** | Puerto 8080, email `alumno@algo.com`, contraseña `123456` |
| **Solución de problemas** | Cambiar puertos en caso de conflicto, luego `down` y `up -d` |

---

> **Tip PostgreSQL (DBA Senior):** Esta configuración con Docker Compose es excelente para desarrollo local. En producción, jamás usaríamos contraseñas en texto plano dentro de un compose file. Usaríamos secrets management (Docker secrets, HashiCorp Vault, o variables de entorno desde sistemas de orquestación). Pero para aprender SQL, está perfecto.

> **Advertencia:** Los volúmenes `postgres_data` contienen archivos binarios propios de PostgreSQL. No intenten abrir o editar esos archivos manualmente — la única forma segura de interactuar con ellos es a través del motor de PostgreSQL.