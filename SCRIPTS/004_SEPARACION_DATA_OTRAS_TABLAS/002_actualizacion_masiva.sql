CREATE TABLE IF NOT EXISTS public.country_bk
(
    code character(3) COLLATE pg_catalog."default" NOT NULL,
    name text COLLATE pg_catalog."default" NOT NULL,
    continent text COLLATE pg_catalog."default" NOT NULL,
    region text COLLATE pg_catalog."default" NOT NULL,
    surfacearea real NOT NULL,
    indepyear smallint,
    population integer NOT NULL,
    lifeexpectancy real,
    gnp numeric(10,2),
    gnpold numeric(10,2),
    localname text COLLATE pg_catalog."default" NOT NULL,
    governmentform text COLLATE pg_catalog."default" NOT NULL,
    headofstate text COLLATE pg_catalog."default",
    capital integer,
    code2 character(2) COLLATE pg_catalog."default" NOT NULL
)

insert into country_bk select * from country;

select * from country_bk;

select * from continent;

select * from country;

select a.name, a.continent, b.code from country a, continent b where a.continent = b.name;

select a.name, a.continent,
(select "code" from continent b where b.name = a.continent)
from country a;

alter table country
drop constraint "country_continent_check";

update country a
set continent = (select b.code from continent b where a.continent = b.name);





