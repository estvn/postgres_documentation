
CREATE SEQUENCE user_seq;

DROP SEQUENCE user_seq;

select nextval('user_seq');

select currval('user_seq');

create table users7(
	id INTEGER PRIMARY KEY DEFAULT nextval('user_seq'),
	name varchar
);

insert into users7 (name) values ('Es');

select * from users7;


