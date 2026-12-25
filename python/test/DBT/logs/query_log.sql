-- created_at: 2026-12-25T01:32:01.770117884+00:00
-- finished_at: 2026-12-25T01:32:01.906305144+00:00
-- elapsed: 136ms
-- outcome: success
-- dialect: snowflake
-- node_id: not available
-- query_id: 01c94bdc-0002-73bd-0000-00103ff66a81
-- desc: execute adapter call
show terse schemas in database DBT_LAB
    limit 10000
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "snowflake_dev", "target_name": "dev"} */;

-- created_at: 2026-12-25T01:32:01.918590378+00:00
-- finished_at: 2026-12-25T01:32:02.066042536+00:00
-- elapsed: 147ms
-- outcome: success
-- dialect: snowflake
-- node_id: model.my_dbt_project.stg_demo
-- query_id: 01c94bdc-0002-73bd-0000-00103ff66a85
-- desc: get_relation > list_relations call
SHOW OBJECTS IN SCHEMA "DBT_LAB"."DBT_DEV" LIMIT 10000;

-- created_at: 2026-12-25T01:32:02.070681984+00:00
-- finished_at: 2026-12-25T01:32:02.235481254+00:00
-- elapsed: 164ms
-- outcome: success
-- dialect: snowflake
-- node_id: model.my_dbt_project.stg_demo
-- query_id: 01c94bdc-0002-73e2-0010-3ff600016e6e
-- desc: execute adapter call
drop view if exists "DBT_LAB"."DBT_DEV"."STG_DEMO" cascade
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.my_dbt_project.stg_demo", "profile_name": "snowflake_dev", "target_name": "dev"} */;

-- created_at: 2026-12-25T01:32:02.236884102+00:00
-- finished_at: 2026-12-25T01:32:04.623400601+00:00
-- elapsed: 2.4s
-- outcome: success
-- dialect: snowflake
-- node_id: model.my_dbt_project.stg_demo
-- query_id: 01c94bdc-0002-73e2-0010-3ff600016e72
-- desc: execute adapter call
create or replace transient  table DBT_LAB.DBT_DEV.stg_demo
    
    
    
    
    as (select 1 as order_id
    )

/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.my_dbt_project.stg_demo", "profile_name": "snowflake_dev", "target_name": "dev"} */;

