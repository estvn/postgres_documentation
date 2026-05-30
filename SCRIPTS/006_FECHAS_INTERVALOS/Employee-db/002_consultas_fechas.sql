
select * from employees
where hire_date > '1998-02-05'
order by hire_date desc;

select max(hire_date) from employees;

select min(hire_date) from employees;

select * from employees where hire_date between '1998-01-01' and '2000-01-01';

