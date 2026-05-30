
select greatest(67,3,45,10);

select coalesce(null, 'ssss', 'Resultó nulo');

select greet_employee('d');

select first_name, greet_employee(first_name) from employees;

create or replace function greet_employee ( employee_name varchar )
returns varchar
as $$

-- DECLARE

BEGIN
	return 'Hola mundo ' || employee_name;
END;

$$
language plpgsql;
