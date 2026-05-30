# Primera Conexión a PostgreSQL con Table Plus

**Objetivos:**

- Conectar Table Plus a PostgreSQL corriendo en Docker
- Verificar el estado de los contenedores antes de conectarse
- Crear una tabla básica (`usuarios`) con estructura simple
- Insertar registros manualmente en la tabla
- Comprender el concepto de **COMMIT** en bases de datos
- Navegar por la interfaz de Table Plus (estructura vs datos)

---

## Requisito Previo: Contenedores en Ejecución

> **Verificación crítica del DBA:** Antes de cualquier conexión, asegúsense de que ambos contenedores estén **verdes** (en ejecución).

| Estado del contenedor | Significado | Acción requerida |
|----------------------|-------------|------------------|
| 🟢 Verde | Corriendo correctamente | Proceder con la conexión |
| 🟡 Amarillo | Iniciándose o con advertencias | Esperar o revisar logs |
| 🔴 Rojo | Detenido o con error | Depurar (revisar `docker compose logs`) |

**Si el estado no es verde:** Ejecutar desde la terminal (en la carpeta del proyecto):
```bash
docker compose down
docker compose up -d
```

---

## Configuración de Conexión en Table Plus

### Paso a paso

| Campo | Valor | Origen del dato |
|-------|-------|-----------------|
| **Nombre de la conexión** | `curso` o `curso-sql` (libre) | Definido por el estudiante |
| **Host/Socket** | `localhost` | El contenedor expone puertos al host |
| **Puerto** | `5432` | Puerto estándar de PostgreSQL |
| **Usuario** | `alumno` | Variable `POSTGRES_USER` en docker-compose.yml |
| **Contraseña** | `123456` | Variable `POSTGRES_PASSWORD` |
| **Base de datos por defecto** | `course_db` | Variable `POSTGRES_DB` |

### Probar la conexión

Antes de guardar, hacer clic en **"Test Connection"** (o botón similar). Todo debe aparecer en **verde**.

> **Tip PostgreSQL (DBA Senior):** Table Plus usa `localhost` porque Docker está mapeando el puerto 5432 del contenedor al 5432 de su máquina. Es como si PostgreSQL estuviera instalado nativamente. Esto funciona en Windows, Mac y Linux gracias a la capa de virtualización de Docker.

---

## Interfaz de Table Plus: Configuración Recomendada

| Elemento | Ubicación | Función |
|----------|-----------|---------|
| **Panel lateral** | Esquina izquierda (botones) | Muestra bases de datos, tablas, vistas, funciones |
| **Panel inferior** | Parte baja (opcional) | Logs y mensajes del sistema (puede ocultarse para principiantes) |
| **Selector Estructura/Datos** | Parte superior central | Alterna entre ver definición de columnas y contenido de la tabla |

> El instructor recomienda **ocultar el panel de logs** inicialmente para reducir ruido visual mientras se aprende.

---

## Creando la Primera Tabla: `usuarios`

### Estructura inicial

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id` | (por defecto) | Llave primaria, identificador único del registro |
| `name` | (por definir) | Nombre del usuario |

### Procedimiento en Table Plus

1. **Hacer clic derecho** en el área de tablas → opción para crear tabla
2. Escribir nombre: `usuarios`
3. Agregar columna `id` (suele venir por defecto)
4. Agregar columna `name`:
   - Hacer clic en las flechas desplegables
   - Seleccionar tipo de dato (por ahora, el que aparezca por defecto funciona)
5. **Guardar la estructura** con `Ctrl + S` (Windows/Linux) o `Cmd + S` (Mac)

> **Concepto clave:** En Table Plus, los cambios de estructura también requieren `COMMIT` (Ctrl/Cmd + S) para ser efectivos.

---

## Entendiendo el COMMIT en PostgreSQL

### Analogía del "modo borrador"

| Estado | Visual en Table Plus | Significado |
|--------|---------------------|-------------|
| **Sin commit** | Texto en otro color (ej. naranja/amarillo) | Cambios solo en memoria, no persisten |
| **Con commit** | Texto en color normal | Cambios escritos en disco (persistentes) |

### ¿Qué pasa si no hago COMMIT?

- Los cambios existen en su sesión actual
- Si cierra Table Plus sin hacer commit → **los cambios se pierden**
- Puede hacer **ROLLBACK** (deshacer) antes del commit

### Comando rápido para commit

| Sistema operativo | Atajo |
|-------------------|-------|
| Windows / Linux | `Ctrl + S` |
| Mac | `Cmd + S` |

> **Tip PostgreSQL (DBA Senior):** En SQL puro, PostgreSQL usa transacciones explícitas con `BEGIN;` y `COMMIT;` o `ROLLBACK;`. Table Plus abstrae esto visualmente, pero por debajo está ejecutando exactamente esas instrucciones. Es una excelente forma de entender el concepto sin escribir SQL todavía.

---

## Insertando Datos: Primeros Registros

### Procedimiento

1. Cambiar a la vista de **DATA** (no estructura)
2. Hacer doble clic en la celda de `name`
3. Escribir un nombre (ej: `Ana`, `Pedro`)
4. Presionar `Enter`
5. Observar que el texto aparece en **color diferente** (esperando commit)
6. Presionar `Ctrl/Cmd + S` para confirmar

### Ejemplo de datos

| id | name |
|----|------|
| 1 | Ana |
| 2 | Pedro |

> **Observación:** El `id` se autogenera automáticamente. No es necesario escribirlo manualmente.

---

## Verificación de Persistencia

**Prueba fundamental:**

1. Cerrar Table Plus
2. Volver a abrir Table Plus
3. Reconectar a la base de datos `course_db`
4. Navegar a la tabla `usuarios` → vista DATA

**Resultado esperado:** Los registros (`Ana`, `Pedro`) siguen ahí.

> Esto demuestra que el COMMIT escribió los datos en el volumen persistente de Docker (`./postgres_data`).

---

## Tabla de Atajos Útiles en Table Plus

| Acción | Atajo (Win/Linux) | Atajo (Mac) |
|--------|-------------------|-------------|
| **COMMIT (guardar cambios)** | `Ctrl + S` | `Cmd + S` |
| **Cambiar entre Estructura/Datos** | (ícono en interfaz) | (ícono en interfaz) |
| **Nueva conexión** | `Ctrl + N` | `Cmd + N` |

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Temas clave** | Conexión a PostgreSQL, creación de tablas, INSERT manual, COMMIT, persistencia |
| **Herramienta** | Table Plus (cliente visual liviano) |
| **Base de datos** | `course_db` |
| **Tabla creada** | `usuarios` (columnas: id, name) |
| **Registros insertados** | Ana, Pedro (ejemplo) |
| **Concepto fundamental** | COMMIT para hacer cambios persistentes |
| **Próxima sesión** | Conexión con pgAdmin (alternativa gratuita) |

---

> **Nota del DBA Senior sobre herramientas:**
> 
> | Herramienta | Ventajas | Desventajas |
|-------------|----------|--------------|
> | **Table Plus** | Ligero, auto completado excelente, interfaz limpia | Trial eventual, requiere pago |
> | **pgAdmin** | Completamente gratuito, estándar de la comunidad PostgreSQL | Más pesado, interfaz más compleja |
> 
> **Mi recomendación:** Aprendan con Table Plus por su simplicidad. Pero sepan usar pgAdmin — en muchos entornos corporativos, es la única herramienta aprobada por políticas de seguridad.

> **Advertencia de seguridad:** Las credenciales (`alumno` / `123456`) son extremadamente débiles. Esto está bien para un entorno de aprendizaje local con Docker. NUNCA usen contraseñas así en producción o en bases de datos accesibles desde internet.