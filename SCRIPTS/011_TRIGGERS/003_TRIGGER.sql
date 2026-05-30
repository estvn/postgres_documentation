
create table "session" (
	id integer generated always as identity primary key,
	user_id integer,
	last_login date
)

call user_login('melissa', '123456');

select * from "session";

select * from session_failed;

create or replace trigger create_session_trigger 
after update on "user"
for each row
execute function create_session_log();

create or replace function create_session_log()
returns trigger 
as $$
	begin
		insert into "session" (user_id, last_login) values (new.user_id, now());
		return new;
	end;
$$ 
language plpgsql;


