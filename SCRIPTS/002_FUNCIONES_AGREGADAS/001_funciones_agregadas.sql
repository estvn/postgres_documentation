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













	