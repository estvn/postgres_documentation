
insert into "user" (username, password)
values ('melissa', crypt('123456', gen_salt('bf')));

alter table "user"
add column last_login date default null;

------

call user_login('melissa', '123456');

select * from "user";

create or replace procedure user_login(user_name varchar, user_password varchar)
as $$
declare
	was_found boolean;
begin
	select count(*) into was_found from "user"
	where username = user_name and password = crypt(user_password, password);

	if(was_found = false) then
		raise exception 'usuario o contraseña no correctos';
	end if;

	update "user" set last_login = now();
	commit;
	raise notice 'usuario encontrado %', user_name;
end;
$$ language plpgsql;



