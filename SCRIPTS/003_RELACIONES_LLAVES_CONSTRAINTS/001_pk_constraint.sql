
select * from country;

select * from city;

select * from countrylanguage;

-- PK CONSTRAINT
alter table country
	add primary key(code);

select * from country where code = 'NLD';

delete from country where code = 'NLD' and code2 = 'NA';