-- created_at: 2026-12-25T02:22:14.281060745+00:00
-- finished_at: 2026-12-25T02:22:16.985370098+00:00
-- elapsed: 2.7s
-- outcome: success
-- dialect: snowflake
-- node_id: not available
-- query_id: 01c94c0e-0002-73e2-0010-3ff600018116
-- desc: execute adapter call
show terse schemas in database DBT_LAB
    limit 10000
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "snowflake_dev", "target_name": "dev"} */;

-- created_at: 2026-12-25T02:22:17.006463923+00:00
-- finished_at: 2026-12-25T02:22:21.128002820+00:00
-- elapsed: 4.1s
-- outcome: success
-- dialect: snowflake
-- node_id: model.my_dbt_project.stg_source_orders
-- query_id: 01c94c0e-0002-73e2-0010-3ff60001811a
-- desc: get_relation > list_relations call
SHOW OBJECTS IN SCHEMA "DBT_LAB"."DBT_DEV" LIMIT 10000;

-- created_at: 2026-12-25T02:22:21.134820883+00:00
-- finished_at: 2026-12-25T02:22:25.632359282+00:00
-- elapsed: 4.5s
-- outcome: success
-- dialect: snowflake
-- node_id: model.my_dbt_project.stg_source_orders
-- query_id: 01c94c0e-0002-73e2-0010-3ff600018122
-- desc: execute adapter call
create or replace   view DBT_LAB.DBT_DEV.stg_source_orders
  
  
  
  
  as (
    select * from DBT_LAB.RAW.ORDERS_FEED
  )
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.my_dbt_project.stg_source_orders", "profile_name": "snowflake_dev", "target_name": "dev"} */;

