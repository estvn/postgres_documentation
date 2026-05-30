

with recursive multiplication_table (base, val, result) as (

	select 5 as base, 1 as val, 5*1 as result
	union
	select 5 as base, val + 1 as val, base * val as result from multiplication_table
	where val < 10

)
select * from multiplication_table;
