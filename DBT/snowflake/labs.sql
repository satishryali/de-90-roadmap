-- Run selected sections in a disposable lab schema, not the normal ingestion schema.
use database DBT_LAB;

-- #4: Keep source('raw', 'orders') and override the physical identifier in --vars.
create table if not exists RETAIL_RAW.ORDERS_FEED_RENAMED clone RETAIL_RAW.ORDERS_FEED;

-- #5: Age every order delivery in a cloned raw schema. Point DBT_RAW_SCHEMA here.
create schema if not exists RETAIL_RAW_STALE clone RETAIL_RAW;
update RETAIL_RAW_STALE.ORDERS_FEED set loaded_at = dateadd(hour, -25, sysdate());

-- #14: Replace DEV_SATISH_LABS with your disposable lab schema.
create or replace function DEV_SATISH_LABS.NORMALIZE_STATUS(value varchar)
returns varchar
language sql
as $$ upper(trim(value, concat(' ', char(9), char(10), char(13)))) $$;

-- #29: Snapshot once before updating or removing a record from this clone.
create schema if not exists RETAIL_RAW_HISTORY clone RETAIL_RAW;
update RETAIL_RAW_HISTORY.CUSTOMERS_FEED
set tier = 'Gold', updated_at = sysdate() where customer_id = 1;
-- Run the snapshots again before running the DELETE:
delete from RETAIL_RAW_HISTORY.CUSTOMERS_FEED where customer_id = 1;

-- #51 and #52: Use a viewer that has access to the corresponding query history.
select query_id, query_tag, warehouse_name, total_elapsed_time, bytes_scanned, partitions_scanned
from table(information_schema.query_history(result_limit => 1000))
where query_tag in ('retail_finance', 'retail_settings_lab')
order by start_time desc;

show tables like 'SETTINGS_TABLE' in schema DEV_SATISH_LABS;
show views like 'SETTINGS_SECURE_VIEW' in schema DEV_SATISH_LABS;
show grants on table DEV_SATISH_LABS.SETTINGS_TABLE;
