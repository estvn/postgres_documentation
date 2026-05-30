# Fundamentos de Bases de Datos — SQL vs NoSQL

**Objetivos:**

- Definir qué es una base de datos y su propósito fundamental
- Diferenciar entre bases de datos relacionales (SQL) y no relacionales (NoSQL)
- Identificar los motores más populares de cada tipo
- Comprender las ventajas y desventajas de cada enfoque
- Reconocer cuándo es apropiado usar cada tipo de base de datos

---

## ¿Qué es una Base de Datos?

> *"Una base de datos no es más que una colección estructurada de información que nos ayuda a mantenerla organizada y tener un acceso sistematizado para consumirla de forma eficiente y rápida."*

### Características fundamentales

| Característica | Descripción |
|----------------|-------------|
| **Estructura** | La información está organizada de forma predecible |
| **Acceso sistematizado** | Mecanismos estandarizados para consultar datos |
| **Eficiencia** | Optimizada para recuperación rápida incluso con grandes volúmenes |
| **Transparencia** | Los usuarios no notan que hay una base de datos detrás |

### ¿Qué pasa en milisegundos?

Cuando accedes a un sitio web moderno, detrás de escena:

1. Abrir conexión a la base de datos
2. Extraer información
3. Procesar y transformar datos
4. Cerrar conexión
5. Mostrar resultado al usuario

> **Tip PostgreSQL (DBA Senior):** El tiempo total de estas operaciones suele ser de 10-200 ms. En bases de datos bien optimizadas, una consulta simple puede ejecutarse en menos de 1 ms. La conexión misma (handshake, autenticación) a menudo toma más tiempo que la consulta.

---

## Comparativa General: SQL vs NoSQL

| Aspecto | SQL (Relacionales) | NoSQL (No relacionales) |
|---------|-------------------|------------------------|
| **Estructura de almacenamiento** | Tablas con filas y columnas | Documentos (JSON), clave-valor, grafos, columnas |
| **Esquema** | Rígido (predefinido) | Flexible (dinámico) |
| **Lenguaje de consulta** | SQL (Structured Query Language) | Varía según el motor |
| **Integridad de datos** | Alta (restricciones, llaves, transacciones ACID) | Variable (depende del motor) |
| **Escalabilidad** | Vertical (mejorar hardware) | Horizontal (más servidores) |
| **Madurez** | Décadas de evolución | Más reciente |

---

## Bases de Datos Relacionales (SQL)

### Analogía fundamental

> *"Lo hacen más o menos como una hoja de Excel que puede tener varias hojas (sheets), que representarían varias tablas."*

### Motores más populares

| Motor | Empresa/Organización | Casos de uso típicos |
|-------|---------------------|---------------------|
| **PostgreSQL** | Comunidad abierta | Aplicaciones empresariales, sistemas financieros |
| **MySQL** | Oracle | Web (WordPress, Facebook históricamente) |
| **SQL Server** | Microsoft | Ecosistema .NET, empresas grandes |
| **Oracle Database** | Oracle | Bancos, sistemas críticos, grandes corporaciones |
| **MariaDB** | Comunidad (fork de MySQL) | Alternativa open source a MySQL |

### Características clave de SQL

| Característica | Explicación |
|----------------|-------------|
| **Esquema predefinido** | Las tablas y sus columnas deben existir antes de insertar datos |
| **Consistencia** | Reglas y restricciones garantizan integridad de la información |
| **Entidades y atributos** | Las tablas son entidades; las columnas son atributos |
| **Velocidad** | Excelente rendimiento incluso con miles de millones de registros |
| **SQL como interfaz** | Lenguaje estándar para comunicarse con la base de datos |

### SQL: Structured Query Language

> *"Aprender SQL no es muy costoso — en un par de horas ya lo dominan (lo básico)."*

```sql
-- Ejemplo de sentencia SQL
SELECT nombre, email 
FROM usuarios 
WHERE edad >= 18 
ORDER BY nombre;
```

---

## Bases de Datos No Relacionales (NoSQL)

### Formato de almacenamiento

Almacenan información típicamente como **documentos** (similar a objetos JSON):

```json
{
  "id": 1,
  "nombre": "Ana",
  "email": "ana@ejemplo.com",
  "direcciones": [
    {"calle": "Principal 123", "ciudad": "Santiago"},
    {"calle": "Norte 456", "ciudad": "Valparaíso"}
  ]
}
```

### Motores más populares

| Motor | Tipo | Característica principal |
|-------|------|-------------------------|
| **MongoDB** | Documentos | Más popular, usa JSON/BSON |
| **Redis** | Clave-Valor | En memoria → extremadamente rápido |
| **Cassandra** | Columnas | Alta escalabilidad horizontal |
| **Cloud Firestore** | Documentos | Firebase/Google Cloud |
| **Neo4j** | Grafos | Relaciones complejas (redes sociales) |

### Características clave de NoSQL

| Característica | Explicación |
|----------------|-------------|
| **Sin esquema rígido** | Puedes agregar campos sobre la marcha sin modificar estructura |
| **Flexibilidad** | Ideal para datos no estructurados o que cambian frecuentemente |
| **Escalabilidad horizontal** | Agregar más servidores (nodos) en lugar de mejorar uno solo |
| **Alto rendimiento** | Optimizados para casos de uso específicos |
| **Tolerancia a fallos** | Diseñados para funcionar incluso con nodos caídos |

---

## Escalabilidad: Vertical vs Horizontal

### Escalabilidad Vertical (SQL tradicional)

```
Antes:                    Después:
┌─────────────┐           ┌─────────────────────┐
│  Servidor   │           │   Servidor          │
│  16 GB RAM  │  ──────►  │   128 GB RAM        │
│  4 vCPUs    │           │   32 vCPUs          │
│  500 GB SSD │           │   4 TB SSD          │
└─────────────┘           │   $$$$$             │
                          └─────────────────────┘
```

**Características:**
- Comprar una computadora más potente
- Migrar la base de datos al nuevo hardware
- Tiene un límite (no puedes mejorar infinitamente)
- Generalmente más cara en el punto alto

### Escalabilidad Horizontal (NoSQL)

```
Antes:                    Después:
┌─────────────┐           ┌─────────────┐
│  Nodo 1     │           │  Nodo 1     │
│  PostgreSQL │           │  Shard A    │
└─────────────┘           └─────────────┘
                          ┌─────────────┐
                          │  Nodo 2     │
                          │  Shard B    │
                          └─────────────┘
                          ┌─────────────┐
                          │  Nodo 3     │
                          │  Shard C    │
                          └─────────────┘
```

**Características:**
- Agregar más servidores (nodos)
- La información se distribuye entre los nodos
- Teóricamente sin límite
- Mejor tolerancia a fallos

> **Nota importante:** Muchas bases SQL modernas (como PostgreSQL con Citus) también soportan escalabilidad horizontal. La distinción no es absoluta.

---

## ¿Cuál es Mejor? SQL o NoSQL?

> *"No hay una respuesta en concreto. Todo va a depender de su visión, flexibilidad y misión para la base de datos."*

### Matriz de decisión

| Si necesitas... | Elige... |
|----------------|----------|
| **Integridad referencial** (que no haya huérfanos, datos inconsistentes) | SQL |
| **Transacciones complejas** (varias operaciones que deben ocurrir juntas) | SQL |
| **Esquema bien definido** que no cambiará mucho | SQL |
| **Consultas complejas** con múltiples joins entre tablas | SQL |
| **Flexibilidad total** para cambiar la estructura sobre la marcha | NoSQL |
| **Escalar horizontalmente desde el día 1** con datos masivos | NoSQL |
| **Velocidad extrema** para operaciones simples (caché, sesiones) | NoSQL (Redis) |
| **Datos no estructurados** (JSON anidado, documentos variables) | NoSQL |

### Migración entre tipos

| Tipo de migración | Complejidad |
|------------------|-------------|
| **SQL → SQL** (ej. PostgreSQL → MySQL) | Moderada (ajustar sintaxis, funciones específicas) |
| **NoSQL → NoSQL** (ej. MongoDB → Firestore) | Moderada (diferentes modelos de datos) |
| **SQL ↔ NoSQL** | **Alta** (modelo de datos completamente diferente) |

> **Tip PostgreSQL (DBA Senior):** He participado en migraciones de SQL a NoSQL y viceversa. Siempre es un proyecto grande. No se toman a la ligera. PostgreSQL hoy en día soporta JSON nativamente (tipo `JSONB`), lo que permite tener lo mejor de ambos mundos: estructura relacional + flexibilidad de documentos.

---

## PostgreSQL en el Ecosistema

| Ventaja de PostgreSQL | Por qué importa |
|-----------------------|-----------------|
| **Open source** | Sin costos de licencia |
| **Estándar ANSI SQL** | Lo que aprendes es portable |
| **Tipos de datos avanzados** | JSON, arrays, rangos, geometría |
| **Extensible** | Puedes crear tipos, funciones, lenguajes |
| **Activo** | Lanzamientos frecuentes, comunidad grande |

---

## Resumen Rápido de la Sesión

| Aspecto | Detalle |
|---------|---------|
| **Instructor** | Fernando Rela |
| **Temas clave** | Definición de base de datos, SQL vs NoSQL, escalabilidad, motores populares |
| **SQL (relacional)** | Tablas, esquema rígido, consistencia, maduro |
| **NoSQL (no relacional)** | Documentos (JSON), esquema flexible, escalabilidad horizontal |
| **SQL populares** | PostgreSQL, MySQL, SQL Server, Oracle |
| **NoSQL populares** | MongoDB, Redis, Cassandra, Firestore |
| **Escalabilidad SQL** | Mayormente vertical (mejorar hardware) |
| **Escalabilidad NoSQL** | Mayormente horizontal (agregar nodos) |
| **Veredicto** | Depende del caso de uso — no hay "mejor" absoluto |
| **Próximo paso** | Comenzar práctica con PostgreSQL |

---

> **Tip Final del DBA Senior:** Si estás empezando, aprende SQL primero. Es más estructurado, tiene décadas de buenas prácticas, y te enseñará a pensar en los datos de forma lógica. Una vez que domines SQL, NoSQL será más fácil de entender porque sabrás qué sacrificas (y qué ganas) al cambiar de paradigma.

> **Dato curioso:** PostgreSQL, que es "SQL", también tiene capacidades NoSQL — puedes almacenar JSON, hacer índices sobre campos JSON, y consultarlo como si fuera un documento. Así que no tienes que elegir tan drásticamente. Aprende bien PostgreSQL y tendrás lo mejor de ambos mundos.