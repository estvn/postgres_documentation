
select * from country where code = 'AFH';

select * from city where countrycode = 'AFH';

select * from countrylanguage where countrycode = 'AFH';

delete from country where code = 'AFH';

update country
set code = 'AFH'
where code = 'AFG';



alter table countrylanguage
drop constraint fk_countrylanguage_country_code;

alter table city
drop constraint fk_city_country_code;

alter table city
add constraint fk_city_country_code foreign key (countrycode) references country(code) 
ON delete cascade on update cascade;

alter table countrylanguage
add constraint fk_countrylanguage_country_code foreign key (countrycode) references country(code)
on delete cascade on update cascade;
