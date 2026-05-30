
select 
	employee_id,
	first_name,
	salary,
	max_salary,
	max_raise(employee_id) as max_raise
from employees
inner join jobs on jobs.job_id = employees.job_id
where employee_id = 206;


create or replace function max_raise (p_employee_id integer)
returns decimal
as $$
	DECLARE	

		v_possible_raise decimal = 0.0;
		v_selected_employee employees%rowtype;
		v_selected_job jobs%rowtype;
		
	BEGIN

		/*
		select j.max_salary, e.salary into v_max_salary, v_salary 
		from employees e
		inner join jobs j on j.job_id = e.job_id
		where e.employee_id = p_employee_id;
		*/

		select * from employees into v_selected_employee
		where employee_id = p_employee_id;

		select * from jobs into v_selected_job
		where job_id = v_selected_employee.job_id;

		v_possible_raise = v_selected_job.max_salary - v_selected_employee.salary;

		if (v_possible_raise < 0) then
			raise exception 'Este empleado tiene un salario que no le corresponde: id:%, nombre:%'
			, v_selected_employee.employee_id, v_selected_employee.first_name;
		else
			return v_possible_raise;
		end if;
	END
$$
language plpgsql;




