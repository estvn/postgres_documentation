

select * from country;


select * from continent;

select a.code as continentCode, a.name as continentName, b.name as countryName
from continent a
full outer join country b on a.code = b.continent
order by countryName desc;

select a.code as continentName, a.name as continentName, b.name as countryName
from country b
full outer join continent a on b.continent = a.code;

