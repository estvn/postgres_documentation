
-- mostrar el pais con mas ciudades

select * from country;

select * from city;

select count(*) as totalCities, b.name as countryName
from country b
inner join city a on a.countrycode = b.code
group by countryName
order by totalCities;
