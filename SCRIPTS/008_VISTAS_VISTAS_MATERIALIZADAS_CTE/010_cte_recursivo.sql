
with recursive bosses as (

	select id, name, reports_to, 1 as depth from employees where id = 5
	union
	select employees.id, employees.name, employees.reports_to, depth + 1 as depth
	from employees
	inner join bosses on bosses.id = employees.reports_to
	where depth < 4
)
select * from bosses;
