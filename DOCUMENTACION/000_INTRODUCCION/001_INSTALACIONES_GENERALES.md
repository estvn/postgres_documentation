
# Sesión 1: Preparación del Entorno y Herramientas Recomendadas

**Objetivos:**

- Comprender que la instalación de PostgreSQL es opcional gracias a alternativas como Docker
- Identificar las herramientas recomendadas (Table Plus, VS Code, pgAdmin) y sus casos de uso
- Aprender a descargar imágenes de Docker para PostgreSQL y pgAdmin
- Conocer los recursos complementarios (hoja de atajos, wallpapers, extensiones)
- Diferenciar entre instalación física vs contenedores para desarrollo

---

## Hoja de Atajos y Documentación Oficial

> **Tip PostgreSQL:** El nombre se puede pronunciar tanto "PostgreSQL" como "Postgres" — ambos son aceptados en la comunidad.

El instructor ha preparado una **hoja de atajos** que incluye:

| Elemento | Descripción |
|----------|-------------|
| **Atajos de teclado** | Para trabajar eficientemente con PostgreSQL |
| **Tipos de datos** | Los más comunes (no todos, pero sí los esenciales) |
| **Operadores** | Strings, matemáticos, comparación |
| **Enlaces subrayados** | Redirigen a la documentación oficial de PostgreSQL |

> **Nota importante:** Esta hoja se actualizará durante el curso, especialmente cuando se cubran triggers, procedimientos almacenados y otros temas avanzados.

**Portabilidad del conocimiento:** Aunque la hoja está enfocada en PostgreSQL, las funcionalidades son prácticamente idénticas en otros motores de bases de datos relacionales. Solo hay pequeños cambios (algún nombre de función u operador específico).

---

## Herramientas Recomendadas (Todas Opcionales)

El instructor enfatiza que **ninguna instalación es obligatoria** — en la siguiente sección enseñará a usar PostgreSQL sin instalar nada localmente. Sin embargo, estas herramientas son **altamente recomendadas**:

### 1. Docker Desktop

| Aspecto | Detalle |
|---------|---------|
| **Costo** | Gratuito |
| **Propósito** | Ejecutar PostgreSQL y pgAdmin en contenedores |
| **Ventaja principal** | Fácil de eliminar sin dejar residuos en el sistema |
| **Alternativa** | Instalación física (deja residuos, más difícil de desinstalar) |

> **Tip PostgreSQL (DBA Senior):** En entornos de desarrollo y aprendizaje, Docker es el estándar de facto. En producción, evaluamos según la política de la empresa, pero para experimentar con múltiples versiones de PostgreSQL (15.3, 16, 17), Docker es insuperable.

### 2. Table Plus

| Aspecto | Detalle |
|---------|---------|
| **Costo** | Trial gratuito (muy útil, aunque eventualmente pide compra) |
| **Ventajas** | Interfaz visual simplificada, auto completado útil, conexión a múltiples motores |
| **Uso en el curso** | Como cliente visual para explorar la base de datos |

### 3. Visual Studio Code

| Aspecto | Detalle |
|---------|---------|
| **Costo** | Gratuito |
| **Propósito** | Editor de código centralizado, manejo de archivos Docker |
| **Extensiones recomendadas** | Para sintaxis de Dockerfiles (se verán más adelante) |

### 4. pgAdmin

| Aspecto | Detalle |
|---------|---------|
| **Versión** | Última (se descargará como imagen Docker) |
| **Propósito** | Interfaz administrativa completa para PostgreSQL |

---

## Configuración de Docker Paso a Paso

### Verificación inicial

```bash
docker --version
```

> Si no obtiene respuesta después de instalar Docker, **reinicie su computadora**.

### Comandos para descargar las imágenes

```bash
# Imagen de PostgreSQL (versión 15.3 - estable al momento del curso)
docker pull postgres:15.3

# Imagen de pgAdmin (última versión)
docker pull dpage/pgadmin4:latest
```

**Comportamiento esperado:**
- Primera ejecución: Descarga las imágenes (puede tomar varios minutos)
- Ejecuciones posteriores: No hace nada (las imágenes ya están almacenadas localmente)

> **Tip PostgreSQL:** Si desea usar PostgreSQL 16 o 17, simplemente cambie el número de versión: `docker pull postgres:16`

### Limpieza (opcional)

Para eliminar las imágenes y liberar espacio:
1. Abrir Docker Desktop
2. Ir a la sección de "Images"
3. Seleccionar y eliminar las imágenes deseadas

---

## Recursos Estéticos (Opcionales)

| Recurso | Descripción |
|---------|-------------|
| **Tema de VS Code** | El instructor usa un tema específico (preguntado frecuentemente por estudiantes) |
| **Paquete de íconos** | Para mejorar la experiencia visual en VS Code |
| **Wallpapers** | Algunos creados por el instructor, otros encontrados y recomendados |

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Temas clave** | Docker, Table Plus, VS Code, pgAdmin, hoja de atajos |
| **Tips PostgreSQL** | Uso de Docker para múltiples versiones, pronunciación "Postgres" |
| **Duración estimada** | No especificada (sesión preparatoria) |
| **Instalaciones obligatorias** | Ninguna (todo es opcional/recomendado) |
| **Comandos clave** | `docker --version`, `docker pull postgres:15.3`, `docker pull dpage/pgadmin4:latest` |

---

> **Nota del DBA Senior:** Este enfoque de "todo opcional" es excelente para reducir la fricción inicial. En mi experiencia, el mayor obstáculo para estudiantes nuevos no es el SQL, sino la instalación y configuración del entorno. Docker resuelve esto elegantemente. Sin embargo, recomiendo que eventualmente aprendan a instalar PostgreSQL nativamente — en entornos corporativos reales, no siempre tendrán permisos para usar Docker.