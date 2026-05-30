
select distinct continent from country order by continent asc;

--alter table country 
--drop constraint country_continent_check;

create table continent (
	code serial not null primary key,
	name text not null
);

select * from continent;

-- INSERT con SELECT
insert into continent (name)
select distinct continent from country order by continent asc;

