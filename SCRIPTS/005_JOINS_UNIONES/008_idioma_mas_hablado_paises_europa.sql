
-- idioma mas hablo por paises de europa

select * from country;

select * from countrylanguage;

select * from language;

select * from continent;

select * from language;


select max(percentage), b.name as languageName, c.name as countryName from countrylanguage a
inner join language b on b.code = a.languagecode
inner join country c on c.code = a.countrycode
inner join continent d on d.code = c.continent
where d.name = 'Europe'
group by languageName, countryName;


select count(*) from country where continent = 5;



select languagecode from (
select count(*), b.languagecode, b."language" from country a
INNER JOIN countrylanguage b on a.code = b.countrycode
where a.continent = 5 and b.isofficial = true
group by b.languagecode, b."language"
order by count(*) desc
limit 1
) as subquery





