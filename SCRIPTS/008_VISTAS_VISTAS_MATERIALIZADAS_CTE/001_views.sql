select * from claps;

select date_trunc('week', created_at) as weeks, count(*) 
from posts 
group by weeks
order by weeks desc;

--

create or replace view comments_per_week as 
select date_trunc('week', posts.created_at) as weeks,
	count(distinct posts.post_id) as number_of_posts,
	sum ( claps.counter ) as total_claps,
	count(*) as number_of_claps
from posts
inner join claps on claps.post_id = posts.post_id
group by weeks
order by weeks desc;

select * from claps where post_id = 1;

select * from comments_per_week;


