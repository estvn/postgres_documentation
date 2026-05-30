
select * from country;

select * from city;

alter table city
add constraint fk_city_country_code foreign key (countrycode) references country(code);

INSERT INTO country
		values('AFG', 'Afghanistan', 'Asia', 'Southern Asia', 652860, 1919, 40000000, 62, 69000000, NULL, 'Afghanistan', 'Totalitarian', NULL, NULL, 'AF');

select * from countrylanguage;

alter table countrylanguage
add constraint fk_countrylanguage_country_code foreign key (countrycode) references country(code);

delete from country where code = 'AFG';



