
-- Count Union - Tarea
-- Total |  Continent
-- 5	  | Antarctica
-- 28	  | Oceania
-- 46	  | Europe
-- 51	  | America
-- 51	  | Asia
-- 58	  | Africa

(select count(*) as total, b.name as continentName
from country a
inner join continent b on b.code = a.continent
where b.name not like '%America%'
group by continentName
)
union
(select count(*) as total, 'America' as continentName
from country a
inner join continent b on b.code = a.continent
where b.name like '%America%'
group by continentName
)
order by total asc;












