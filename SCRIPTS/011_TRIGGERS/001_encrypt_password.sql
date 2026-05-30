
create extension pgcrypto;

delete from "user" where user_id = 2;

ALTER TABLE "user" ADD CONSTRAINT uq_user_username UNIQUE (username);

insert into "user" (username, password)
values ('melissa', crypt('123456', gen_salt('bf')));

select count(*) from "user" where username = 'melissa' and password = crypt('123456', password);

select * from "user";

create table "user" (
	user_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	username varchar,
	password varchar
);
