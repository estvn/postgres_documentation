
select max_raise(100);

select * from employees where employee_id = 206;

select * from jobs where job_id = 2;

update employees
set salary = 15000
where employee_id = 206;

update jobs
set max_salary = 25000
where job_id = 1;

select
	current_date as "date",
	salary,
	max_raise(employee_id),
	max_raise(employee_id) * 0.5 as amount,
	5 as percentage
from employees;

select * from raise_history;

call controlled_raise(1);


create or replace procedure controlled_raise (percentage NUMERIC ) 
as $$
declare 
	real_percentage NUMERIC(8,2);
	total_employees int;

begin
	real_percentage = percentage / 100;

	insert into raise_history (date, employee_id, base_salary, amount, percentage)
	select
		current_date as "date",
		employee_id,
		salary,
		max_raise(employee_id) * real_percentage as amount,
		percentage
	from employees;

	update employees
		set salary = (max_raise(employee_id) * real_percentage) + salary;

	commit;

	select count(*) into total_employees from employees;
	raise notice 'afectados % empleados', total_employees;

end;
$$ language plpgsql;





