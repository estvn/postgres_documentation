-- between
select followers from users 
	where 
		followers between 4600-1 and 4700+1 
	order by followers asc;

-- funciones agregadas

select 
	count(*) as total_users,
	min(followers) as min_followers,
	max(followers) as max_followers,
	round(avg(followers)) as avg_followers,
	sum(followers) / count(*) as avg_followers
from users;

-- group by

select count(*), followers
from users
group by followers
order by followers desc;

-- having

select
	count(*),
	country
from users
	group by country
	having count(*) >= 7 
order by count(*) desc,  country desc;

-- distinct

select distinct country from users order by country asc;

-- group by con funciones

select * from users;

select 
	count(*),
	substring(email, position('@' in email) + 1) as domain
from users
group by domain
having count(*) > 1
order by domain asc;









	