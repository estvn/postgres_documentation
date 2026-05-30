
create table employees (
	id integer generated always as identity primary key,
	name varchar,
	reports_to integer
);

INSERT INTO employees (name, reports_to) VALUES
('Jefe Carlos', NULL),
('SubJefe Susana', 1),
('SubJefe Juan', 1),
('Gerente Pedro', 3),
('Gerente Melissa', 3),
('Gerente Carme', 2),
('SubGerente Ramiro', 5),
('Programador Fernando', 7),
('Programador Eduardo', 7),
('Presidente Karla', NULL);

select * from employees where reports_to = 1
union
select * from employees where reports_to in (2,3)
union
select * from employees where reports_to in (4,5,6);




