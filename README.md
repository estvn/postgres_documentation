# 🐘 Documentación de PostgreSQL

> Un curso completo de PostgreSQL en español, estructurado lección por lección, con scripts SQL y un entorno Docker listo para usar.

---

## ¿Qué es esto?

Este repositorio es un **curso completo y estructurado de PostgreSQL escrito en español**, organizado en lecciones bajo `DOCUMENTACION/`, con scripts SQL de práctica en `SCRIPTS/` y un entorno reproducible con Docker en `docker-compose/`. Está pensado para **desarrolladores, analistas de datos y autodidactas** que quieran aprender SQL y bases de datos relacionales desde los fundamentos hasta temas avanzados como vistas, funciones, procedimientos y triggers.

El contenido está basado en / inspirado por el **curso de PostgreSQL de [Fernando Herrera ("Klerith")](https://gist.github.com/Klerith/591fff6e2a393f19beb698ed44f0aa5e)**.

---

## 📦 Requisitos

- **[Docker](https://www.docker.com/)** y **Docker Compose** (forma recomendada de levantar el entorno).
- Alternativamente, una instalación **local de PostgreSQL** también funciona perfectamente.

**Clientes recomendados** para conectarte a la base de datos:

- [TablePlus](https://tableplus.com/)
- [pgAdmin](https://www.pgadmin.org/) (ya incluido en el entorno Docker)
- [DBeaver](https://dbeaver.io/)

---

## 🚀 Cómo levantar el entorno

```bash
# Levantar PostgreSQL + pgAdmin en segundo plano
cd docker-compose
docker compose up -d

# Detener y eliminar los contenedores
docker compose down
```

### Datos de conexión (PostgreSQL)

| Parámetro  | Valor       |
| ---------- | ----------- |
| Host       | `localhost` |
| Puerto     | `5433`      |
| Usuario    | `alumno`    |
| Contraseña | `123456`    |
| Base       | `course-db` |

### pgAdmin 4

| Parámetro | Valor                                            |
| --------- | ------------------------------------------------ |
| URL       | [http://localhost:8081](http://localhost:8081)   |
| Email     | `alumno@google.com`                              |
| Contraseña| `123456`                                         |

> Dentro de pgAdmin, al registrar el servidor usá el host `my-database` (nombre del servicio en la red de Docker) y el puerto interno `5432`.

---

## 📚 Contenido del curso

| Sección | Tema | Lecciones |
| :-----: | ---- | :-------: |
| 00 | [Introducción al Curso](DOCUMENTACION/000_INTRODUCCION/README.md) | 2 |
| 01 | [Configuración del Entorno](DOCUMENTACION/001_CONFIGURACION_ENTORNO/README.md) | 4 |
| 02 | [Generalidades de SQL](DOCUMENTACION/002_GENERALIDADES/README.md) | 10 |
| 03 | [Funciones Agregadas, Agrupamiento y Ordenamiento](DOCUMENTACION/003_FUNCIONES_AGREGADAS_AGRUPAMIENTO_ORDENAMIENTO/README.md) | 10 |
| 04 | [Relaciones, Llaves y Constraints](DOCUMENTACION/004_RELACIONES_LLAVES_CONSTRAINTS/README.md) | 13 |
| 05 | [Separación de Datos en Otras Tablas](DOCUMENTACION/005_SEPARACION_DATA_OTRAS_TABLAS/README.md) | 4 |
| 06 | [Joins y Uniones](DOCUMENTACION/006_JOINS_UNIONES/README.md) | 10 |
| 07 | [Fechas e Intervalos](DOCUMENTACION/007_FECHAS_INTERVALOS/README.md) | 6 |
| 08 | [Generación de Claves Primarias](DOCUMENTACION/008_GENERACION_CLAVES_PRIMARIAS/README.md) | 5 |
| 09 | [Diseño de Bases de Datos](DOCUMENTACION/009_DISENO_BASE_DATOS/README.md) | 6 |
| 10 | [Vistas, Vistas Materializadas y CTE](DOCUMENTACION/010_VISTAS_VISTAS_MATERIALIZADAS_CTE/README.md) | 10 |
| 11 | [Funciones Personalizadas](DOCUMENTACION/011_FUNCIONES_PERSONALIZADAS/README.md) | 5 |
| 12 | [Procedimientos Almacenados](DOCUMENTACION/012_PROCEDIMIENTOS_ALMACENADOS/README.md) | 5 |
| 13 | [Triggers](DOCUMENTACION/013_TRIGGERS/README.md) | 5 |

---

## 🗂️ Estructura del repositorio

```text
postgres_documentation/
├── DOCUMENTACION/                 # Lecciones del curso (teoría + ejemplos)
│   ├── 000_INTRODUCCION/
│   │   ├── README.md              # Índice de la sección
│   │   └── archives/
│   │       └── postgres-cheatsheet.pdf
│   ├── 001_CONFIGURACION_ENTORNO/
│   │   └── README.md
│   ├── ...                        # Una carpeta por sección, con su README
│   └── 013_TRIGGERS/
│       └── README.md
│
├── SCRIPTS/                       # Scripts SQL de práctica por tema
│   └── ...                        # Consultas y ejemplos por sección
│
├── docker-compose/                # Entorno reproducible
│   └── docker-compose.yml         # PostgreSQL 16 + pgAdmin 4
│
└── README.md                      # Este archivo
```

---

## 🧭 Ruta de aprendizaje recomendada

1. **00 · Introducción** — qué es PostgreSQL y para qué sirve. Tené a mano el [cheatsheet en PDF](DOCUMENTACION/000_INTRODUCCION/archives/postgres-cheatsheet.pdf).
2. **01 · Configuración del entorno** — levantá Docker y conectate con tu cliente favorito.
3. **02 · Generalidades** — primeras consultas y sintaxis básica de SQL.
4. **03 · Funciones agregadas, agrupamiento y ordenamiento** — reportes y resúmenes de datos.
5. **04 · Relaciones, llaves y constraints** — modelado relacional y reglas de integridad.
6. **05 · Separación de data en otras tablas** — normalización en la práctica.
7. **06 · Joins y uniones** — combinar información de varias tablas.
8. **07 · Fechas e intervalos** — trabajar con tiempo en PostgreSQL.
9. **08 · Generación de claves primarias** — secuencias, `SERIAL` y UUIDs.
10. **09 · Diseño de base de datos** — pensar el esquema antes de escribir SQL.
11. **10 · Vistas, vistas materializadas y CTE** — abstracciones y consultas reutilizables.
12. **11 · Funciones personalizadas** — extender PostgreSQL con tu propia lógica.
13. **12 · Procedimientos almacenados** — encapsular operaciones complejas.
14. **13 · Triggers** — automatizar reacciones a cambios en los datos.

> Recomendación: avanzá en orden. Cada sección asume los conceptos de la anterior.

---

## 🤝 Contribuciones

¿Querés mejorar el material? ¡Bienvenido!

1. Hacé un **fork** del repositorio.
2. Creá una **rama** descriptiva (por ejemplo `docs/mejora-seccion-joins`).
3. Mantené los cambios **enfocados** (una mejora por PR).
4. Usá **[Conventional Commits](https://www.conventionalcommits.org/es/)** (`docs:`, `fix:`, `feat:`, etc.).
5. Abrí un **Pull Request** describiendo qué cambiaste y por qué.

---

## 📄 Créditos

Este curso está basado en / inspirado por el trabajo de **Fernando Herrera ("Klerith")**.

- 🔗 Cheatsheet de referencia: <https://gist.github.com/Klerith/591fff6e2a393f19beb698ed44f0aa5e>
- 📄 Cheatsheet en PDF (local): [`DOCUMENTACION/000_INTRODUCCION/archives/postgres-cheatsheet.pdf`](DOCUMENTACION/000_INTRODUCCION/archives/postgres-cheatsheet.pdf)

---

<p align="center"><sub>Hecho con 🐘 y SQL · Documentación de PostgreSQL</sub></p>
