
select * from users;

select 
	id,
	upper(name) as upper_name,
	lower(name) as lower_name,
	length(name) as length_name,
	name,
	'*' || id || '-' || name || '*' as contated_name,
	concat('*',id,'-',name,'*')
from users;

select 
	position('E' in name) as name,
	substring(name, 0, 5)
from users

select 
	substring(name, 0, position(' ' in name)) as name,
	substring(name, position(' ' in name) + 1 ) as name
	--TRIM(substring(name, position(' ' in name) )) as name
from users;

alter table users
add column first_name varchar(100) default null,
add column last_name varchar(100) default null

select * from users

update users
set 
first_name = substring(name, 0, position(' ' in name)),
last_name = substring(name, position(' ' in name) +1);
