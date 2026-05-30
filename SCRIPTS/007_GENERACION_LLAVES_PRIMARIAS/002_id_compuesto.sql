

create table usersDual (
	id1 int generated always as identity,
	id2 int generated always as identity,
	primary key(id1, id2)
)

alter table usersDual add column name varchar;

insert into usersDual (name) values ('Es');

select * from usersDual;
