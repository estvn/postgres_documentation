
select count(*) as total, b.name 
from country a
inner join continent b on a.continent = b.code
group by b.name
union
select 0 as total, b.name 
from country a
right join continent b on a.continent = b.code
where a.continent is null
order by total desc;

