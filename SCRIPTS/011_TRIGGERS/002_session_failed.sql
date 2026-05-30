
create table session_failed (
	id integer generated always as identity primary key,
	username varchar,
	"when" timestamp
);



call user_login('melissa', '1234567');

select * from "user";

select * from session_failed;


create or replace procedure user_login(user_name varchar, user_password varchar)
as $$
declare
	was_found boolean;
begin
	select count(*) into was_found from "user"
	where username = user_name and password = crypt(user_password, password);

	if(was_found = false) then
		insert into session_failed (username, "when") values (user_name, now());
		commit;
		raise exception 'usuario o contraseña no correctos';
	end if;

	update "user" set last_login = now();
	commit;
	raise notice 'usuario encontrado %', user_name;
end;
$$ language plpgsql;



