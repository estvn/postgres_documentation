
select * from country;

select * from continent;

select a.code as continentCode, a.name as continentName, b.name as countryName
from continent a
left join country b on b.continent = a.code
where b.continent is null
order by countryName desc;



