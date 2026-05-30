
-- idiomas oficiales que se hablan por continente

select * from country;

select * from countrylanguage;

select * from continent;

/*
select count(*) as total, b.name from countrylanguage a
inner join country b on a.countrycode = b.code
group by b.name;

select a.language, b.name from countrylanguage a
inner join country b on a.countrycode = b.code
where isofficial = true;
*/

select distinct a.language, b.name, c.name as continent from countrylanguage a
inner join country b on a.countrycode = b.code
inner join continent c on c.code = b.continent
where isofficial = true;

select count(*), continent from (
	select distinct a.language, b.name, c.name as continent 
	from countrylanguage a
		inner join country b on a.countrycode = b.code
		inner join continent c on c.code = b.continent
	where isofficial = true
) as total
group by continent
order by continent;

select distinct count(*), c.name
from countrylanguage a 
	inner join country b on a.countrycode = b.code
	inner join continent c on c.code = b.continent
where a.isofficial = true
group by c.name
order by c.name;




