
select * from employees;

select now(), current_date, current_time;

select date_part('minutes', now()), date_part('hours', now()), date_part('seconds', now());

select 
	(select count(*) from employees) as total,
	(select sum(salary) from employees) as total;