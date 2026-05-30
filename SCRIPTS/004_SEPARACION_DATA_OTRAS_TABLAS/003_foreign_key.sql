
select * from country_bk;

select * from continent;

select * from country;

alter table country 
alter column continent type int4 
using continent::integer;

alter table country 
add constraint fk_country_continent foreign key(continent) references continent(code);

drop table country_bk;
