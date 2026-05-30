
create materialized view comments_per_week_mat as 
select date_trunc('week', posts.created_at) as weeks,
	count(distinct posts.post_id) as number_of_posts,
	sum ( claps.counter ) as total_claps,
	count(*) as number_of_claps
from posts
inner join claps on claps.post_id = posts.post_id
group by weeks
order by weeks desc;

refresh materialized view comments_per_week_mat;

select * from comments_per_week_mat;

select * from comments_per_week;

select * from posts;

update posts
set created_at = '2026-12-20 16:22:33.816'
where post_id = 3;
