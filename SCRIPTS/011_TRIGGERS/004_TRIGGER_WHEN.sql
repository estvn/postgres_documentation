

alter table "user"
alter column last_login type timestamp;

call user_login('melissa', '123456');

select * from "session";

select * from "user";

select * from session_failed;

drop trigger create_session_trigger on "user";

create or replace trigger create_session_trigger 
after update on "user"
for each row
when (old.last_login is distinct from new.last_login)
execute function create_session_log();
