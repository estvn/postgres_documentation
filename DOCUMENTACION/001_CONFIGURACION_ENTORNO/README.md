# 001 · Configuración del Entorno

Esta sección cubre todo lo necesario para levantar un entorno de trabajo funcional con PostgreSQL. Se exploran dos enfoques: uno local con Docker Compose y otro en la nube sin instalaciones, junto con las principales herramientas cliente para conectarse y operar la base de datos.

## Contenido

| # | Lección | Descripción |
|---|---------|-------------|
| 1 | [Levantando PostgreSQL y pgAdmin con Docker Compose](001_AMBIENTE_RECOMENDADO.md) | Explica cómo crear la carpeta de trabajo, configurar el archivo `docker-compose.yml` y levantar los contenedores de PostgreSQL y pgAdmin. |
| 2 | [Primera Conexión a PostgreSQL con Table Plus](002_CONFIGURANDO_TABLE_PLUS.md) | Muestra cómo conectar Table Plus a PostgreSQL corriendo en Docker, crear una tabla básica e insertar registros aplicando COMMIT. |
| 3 | [Conexión a PostgreSQL con pgAdmin (Alternativa Gratuita)](003_PGADMIN.md) | Detalla cómo conectar pgAdmin a PostgreSQL en Docker, aclarando por qué usar el nombre del contenedor como host en lugar de `localhost`. |
| 4 | [Alternativa sin Docker — PostgreSQL Serverless con Neon.tech](004_NEOTECH.md) | Presenta Neon.tech como opción gratuita en la nube para quienes no pueden o no quieren usar Docker, incluyendo conexión desde Table Plus. |

---

## Navegación

[⬅️ Anterior: Introducción al Curso](../000_INTRODUCCION/README.md) · [⬆️ Índice general](../../README.md) · [Siguiente: Generalidades de SQL ➡️](../002_GENERALIDADES/README.md)
