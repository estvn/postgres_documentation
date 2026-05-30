
create extension if not exists "uuid-ossp";

drop extension "uuid-ossp";

select gen_random_uuid(), uuid_generate_v4();

create table users6 (
	user_id UUID default uuid_generate_v4() primary key,
	username varchar
);

insert into users6 (username) values ('Es');

select * from users6;