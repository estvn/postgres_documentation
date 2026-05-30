
select * from regions;

call sp_insert_region(5, 'Central America');


create or replace procedure sp_insert_region (int, varchar)
as $$
begin
	insert into regions (region_id, region_name ) values ($1, $2);
	raise notice '%, %', $1, $2;
	commit;
end;
$$
language plpgsql;
