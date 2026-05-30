
-- nombre de la tabla en memoria
-- campos que vamos a tener
with recursive countdown(val) as (

	-- inicializacion, primer nivel o campos a tener
	select 5 as val
	--values (10)

	UNION	

	-- queries que vamos a tener
	select val -1 from countdown where val > 1
)
-- select de los campos
select * from countdown;


with recursive countup(val) as (
	select 1 as val
	UNION
	select val + 1 from countup where val < 10
)
select * from countup
