
select * from country where code = 'NLD';

select distinc 

alter table country add check(surfacearea > 0);

update country
set surfacearea = 0
where code = 'NLD';

select distinct continent from country;

alter table country
	add check (continent IN ('Asia','South America','North America','Oceania','Antarctica','Africa','Europe')::boolean)

update country 
set continent = 'xd'
where code = 'NLD';

select name, continent from country where lower(name) IN ('honduras', 'costa rica', 'el salvador', 'guatemala', 'panama', 'nicaragua', 'belice');

alter table country
drop constraint "country_continent_check";

alter table country
add check (continent IN ('Asia','South America','North America','Oceania','Antarctica','Africa','Europe','Central America')::boolean)

update country 
set continent = 'Central America'
where lower(name) IN ('honduras', 'costa rica', 'el salvador', 'guatemala', 'panama', 'nicaragua', 'belice');


