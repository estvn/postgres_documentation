
create table users (
	name varchar(10) unique
);

select * from users;

select * from users where name LIKE '_o%';

insert into users (name) values ('est');

delete from users where name LIKE '_o%';

drop table users;

truncate table users;