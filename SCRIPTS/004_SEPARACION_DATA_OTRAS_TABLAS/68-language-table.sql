

-- Tarea con countryLanguage

-- Crear la tabla de language

-- Sequence and defined type
CREATE SEQUENCE IF NOT EXISTS language_code_seq;


-- Table Definition
CREATE TABLE "public"."language" (
    "code" int4 NOT NULL DEFAULT 	nextval('language_code_seq'::regclass),
    "name" text NOT NULL,
    PRIMARY KEY ("code")
);

-- Crear una columna en countrylanguage
ALTER TABLE countrylanguage
ADD COLUMN languagecode varchar(3);


-- Empezar con el select para confirmar lo que vamos a actualizar

select * from countrylanguage;

select * from language;

alter table language 
add constraint unique_language unique (name);

insert into language (name) 
select distinct language from countrylanguage;

-- Actualizar todos los registros

select * from countrylanguage;

select * from language;

select a.code from language a, countrylanguage b where a.name = b.language;

select a.language, (select b.code from language b where a.language = b.name) from countrylanguage a;

update countrylanguage a
set languagecode = (select b.code from language b where a.language = b.name);

-- Cambiar tipo de dato en countrylanguage - languagecode por int4

alter table countrylanguage
alter column languagecode type int4
using languagecode::integer;

-- Crear el forening key y constraints de no nulo el language_code

alter table countrylanguage
add constraint fl_countrylanguage_code foreign key (languagecode) references language(code);

-- Revisar lo creado

select count(*) from countrylanguage;

select * from language;

select a.language, b.name
from countrylanguage a
inner join language b on b.code = a.languagecode;