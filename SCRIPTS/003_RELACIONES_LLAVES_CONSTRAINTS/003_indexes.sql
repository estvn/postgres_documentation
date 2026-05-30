
select * from country;

select name from country where name = 'Honduras';

select continent from country where continent = 'Africa';

drop index "unique_country_name";

-- unique porque este campo no tiene valores repetidos

create unique index "unique_country_name" on country(name);

create index "continent_name" on country(continent);
