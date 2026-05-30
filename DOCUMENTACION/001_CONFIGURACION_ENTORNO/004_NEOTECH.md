# Alternativa sin Docker — PostgreSQL Serverless con Neon.tech

**Objetivos:**

- Conocer una alternativa a Docker para quienes no quieren instalaciones locales
- Crear una base de datos PostgreSQL gratuita en la nube con Neon.tech
- Obtener y comprender la cadena de conexión (connection string)
- Conectar Table Plus a Neon.tech (PostgreSQL serverless)
- Crear la tabla `users` y realizar operaciones básicas en la nube
- Comparar enfoques: Docker local vs nube serverless

---

## ¿Por qué una alternativa sin Docker?

| Razón | Explicación |
|-------|-------------|
| **Evitar instalaciones** | No requiere Docker, ni contenedores, ni configuraciones locales |
| **Computadoras con recursos limitados** | Docker puede consumir muchos recursos en equipos antiguos |
| **Problemas de compatibilidad** | Algunos sistemas operativos o versiones tienen conflictos con Docker |
| **Simplicidad extrema** | Solo un navegador y conexión a internet |
| **Persistencia en la nube** | Los datos no ocupan espacio en disco local |

> **Nota del DBA Senior:** En mi experiencia profesional, bases de datos serverless como Neon.tech, Supabase o Aiven son cada vez más comunes para desarrollo y prototipos. Para producción, requieren evaluación de costos, compliance y latencia.

---

## Neon.tech: Características Clave

| Aspecto | Detalle |
|---------|---------|
| **Modelo** | Serverless PostgreSQL (base de datos como servicio) |
| **Tipo gratuito** | Muy generoso para aprendizaje y prototipos |
| **Versión de PostgreSQL** | Última disponible (16 al momento del curso) |
| **Persistencia** | Datos almacenados en la nube (no localmente) |
| **Costo de versión pro** | Pago por uso (no necesario para este curso) |
| **Caso de uso recomendado** | Aprendizaje, prototipos, desarrollo sin infraestructura |

> **Advertencia importante:** No es completamente gratuita (el tier gratuito es muy bueno, pero tiene límites). Para este curso, el tier gratuito es **más que suficiente**.

---

## Creación de una Base de Datos en Neon.tech

### Paso 1: Registro

1. Ir a [neon.tech](https://neon.tech)
2. Hacer clic en **"Sign In"**
3. Autenticarse con GitHub, Google u otro proveedor

### Paso 2: Crear proyecto

| Campo | Valor sugerido |
|-------|----------------|
| **Nombre del proyecto** | `curso-db` (o similar) |
| **Versión de PostgreSQL** | Última disponible (ej. 16) |
| **Región** | La más cercana a su ubicación (recomendada por defecto) |

> **Tip PostgreSQL:** No esperen cambios drásticos entre versiones 15 y 16. Cada versión añade funcionalidades y mejoras de rendimiento, pero no suele haber "breaking changes" que afecten SQL básico. Las migraciones entre versiones mayores requieren verificación y a veces ajustes.

### Paso 3: Proyecto creado

Una vez creado, Neon proporciona una **cadena de conexión** (connection string) con este formato:

```
postgresql://[usuario]:[contraseña]@[host]:[puerto]/[base_de_datos]
```

**Ejemplo (datos ficticios):**
```
postgresql://fernando_github:abc123xyz@ep-cool-dawn-123456.us-east-2.aws.neon.tech:5432/curso-db
```

---

## Desglose de la Cadena de Conexión

| Componente | Posición | Ejemplo | Propósito |
|------------|----------|---------|-----------|
| **Protocolo** | `postgresql://` | `postgresql://` | Indica que es PostgreSQL |
| **Usuario** | Antes del `:` | `fernando_github` | Usuario de la base de datos |
| **Contraseña** | Entre `:` y `@` | `abc123xyz` | Credencial de acceso |
| **Host** | Entre `@` y `:` | `ep-cool-dawn-123456.us-east-2.aws.neon.tech` | Dirección del servidor |
| **Puerto** | Después del `:` y antes del `/` | `5432` | Puerto estándar |
| **Base de datos** | Después del `/` | `curso-db` | Base de datos por defecto |

---

## Conexión desde Table Plus a Neon.tech

### Configuración en Table Plus

| Campo de Table Plus | Extraer de la cadena de conexión | Ejemplo |
|---------------------|----------------------------------|---------|
| **Host/Socket** | Desde `@` hasta `:` | `ep-cool-dawn-123456.us-east-2.aws.neon.tech` |
| **Puerto** | Después del host (usualmente 5432) | `5432` |
| **Username** | Antes del `:` en la cadena | `fernando_github` |
| **Password** | Entre `:` y `@` | `abc123xyz` |
| **Database** | Después del último `/` | `curso-db` |

### Procedimiento

1. Expandir toda la cadena de conexión (copiar completa)
2. Extraer cada componente según la tabla anterior
3. Crear nueva conexión PostgreSQL en Table Plus
4. Pegar cada valor en su campo correspondiente
5. Hacer clic en **"Test Connection"** (todo debe aparecer en verde)
6. Guardar la conexión

> **Importante:** No es necesario copiar todo el string en un solo campo. Cada componente va por separado.

---

## Creación de Tabla en Neon.tech (vía Table Plus)

### Tabla `users` con serial ID

| Columna | Tipo de dato | Propiedades |
|---------|--------------|-------------|
| `id` | `SERIAL` | Auto-incrementable (llave primaria) |
| `name` | `VARCHAR` | Texto variable |

> **Tip PostgreSQL (DBA Senior):** `SERIAL` es un "pseudo-tipo" que automáticamente crea una secuencia (`SEQUENCE`) y asigna el siguiente valor en cada `INSERT`. Para tablas grandes (millones de filas), prefiero `BIGSERIAL` o `IDENTITY` (PostgreSQL 10+), pero para aprendizaje, `SERIAL` está perfecto.

### Procedimiento

1. En Table Plus, conectados a Neon.tech
2. Crear tabla `users`
3. Agregar columna `id` con tipo `SERIAL`
4. Agregar columna `name` con tipo `VARCHAR`
5. Presionar `Ctrl/Cmd + S` para hacer **COMMIT** (aplicar cambios)

---

## Insertar Datos de Prueba

### Método visual (Table Plus)

1. Cambiar a vista **DATA**
2. Hacer doble clic en columna `name`
3. Escribir nombres: `Fernando`, `Melisa`, `Pedro`
4. Presionar `Ctrl/Cmd + S` para COMMIT

### Resultado esperado

| id | name |
|----|------|
| 1 | Fernando |
| 2 | Melisa |
| 3 | Pedro |

> **Diferencia clave:** Estos datos NO están en su computadora local. Están en la infraestructura de Neon.tech (AWS, en la región que seleccionaron).

---

## Comparativa: Docker Local vs Neon.tech (Serverless)

| Aspecto | Docker Local | Neon.tech |
|---------|--------------|-----------|
| **Instalación requerida** | Docker Desktop | Ninguna (solo navegador) |
| **Espacio en disco** | ~1-2 GB (imágenes + datos) | 0 bytes local |
| **Conexión a internet** | Solo para descargar imágenes | Requerida para trabajar |
| **Velocidad** | Muy rápida (local) | Depende de la latencia de internet |
| **Persistencia de datos** | Local (volúmenes) | Nube (cuenta de Neon) |
| **Portabilidad** | Limitada a la máquina | Accesible desde cualquier lugar |
| **Costo** | 100% gratuito | Gratis (tier limitado) |
| **Casos de uso** | Desarrollo local, pruebas aisladas | Prototipos, aprendizaje, colaboración |
| **Recomendación del instructor** | Método principal | Alternativa para quienes no pueden usar Docker |

---

## Limitaciones del Tier Gratuito de Neon.tech

| Recurso | Límite del tier gratuito |
|---------|--------------------------|
| **Almacenamiento** | ~500 MB - 1 GB (suficiente para el curso) |
| **Compute** | Se "duerme" después de inactividad |
| **Conexiones simultáneas** | Limitadas pero suficientes |
| **Proyectos** | Número limitado |

> **Nota importante:** Si la base de datos se duerme por inactividad, la primera conexión después de un tiempo tomará unos segundos en "despertar". Es normal en serverless.

---

## ¿Qué no se pierde al usar Neon.tech?

- ✅ **No** se necesita Docker
- ✅ **No** se necesita PostgreSQL instalado localmente
- ✅ **No** se preocupan por volúmenes, contenedores o puertos
- ❌ **No** pueden trabajar sin conexión a internet
- ❌ **No** pueden acceder si olvidan credenciales
- ❌ **No** es recomendable para datos sensibles (aunque es seguro, el tier gratuito no es para producción)

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Temas clave** | Neon.tech (serverless PostgreSQL), cadena de conexión, alternativas a Docker |
| **Servicio** | Neon.tech (base de datos en la nube, tier gratuito) |
| **Configuración** | Proyecto, versión PostgreSQL, región |
| **Conexión** | Table Plus usando componentes de la cadena de conexión |
| **Tabla creada** | `users` (id SERIAL PK, name VARCHAR) |
| **Datos insertados** | Fernando, Melisa, Pedro |
| **Dónde se almacenan** | En la nube (infraestructura Neon/AWS) |
| **Recomendación** | Método principal = Docker; alternativa = Neon.tech |

---

> **Tip Final del DBA Senior:** Neon.tech usa una arquitectura interesante: separa almacenamiento (S3-like) de compute. Esto permite cosas como branching de bases de datos (como Git, pero para datos). No lo necesitaremos en este curso, pero es bueno saber que existe. Para aprendizaje de SQL, tanto Docker local como Neon.tech son perfectamente válidos. Elegí el que mejor se adapte a tu flujo de trabajo.

> **Advertencia de costos:** Siempre verificar los límites del tier gratuito. He visto estudiantes que dejan proyectos olvidados y luego se sorprenden. Neon.tech es generoso, pero no ilimitado. Para este curso, cero preocupaciones.