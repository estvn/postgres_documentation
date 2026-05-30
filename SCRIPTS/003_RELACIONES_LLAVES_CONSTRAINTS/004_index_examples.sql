
select * from city;

create unique index "unique_name_countrycode_district" on city (name, countrycode, district)

create index "idx_city_district" on city (district);

select * from city where 
name = 'Jinzhou' and
countrycode = 'CHN' and
district = 'Liaoning';

update city 
set name = 'Jinzhou old'
where id = 2238