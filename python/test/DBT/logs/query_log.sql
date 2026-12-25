-- created_at: 2026-12-25T01:51:53.947735388+00:00
-- finished_at: 2026-12-25T01:51:54.031888147+00:00
-- elapsed: 84ms
-- outcome: success
-- dialect: snowflake
-- node_id: not available
-- query_id: 01c94bef-0002-73bd-0000-00103ff66bbd
-- desc: execute adapter call
show terse schemas in database DBT_LAB
    limit 10000
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "snowflake_dev", "target_name": "dev"} */;

-- created_at: 2026-12-25T01:51:54.040889455+00:00
-- finished_at: 2026-12-25T01:51:54.136933192+00:00
-- elapsed: 96ms
-- outcome: success
-- dialect: snowflake
-- node_id: seed.my_dbt_project.status_codes
-- query_id: 01c94bef-0002-73bd-0000-00103ff66bc1
-- desc: get_relation > list_relations call
SHOW OBJECTS IN SCHEMA "DBT_LAB"."DBT_DEV" LIMIT 10000;

-- created_at: 2026-12-25T01:51:54.146318251+00:00
-- finished_at: 2026-12-25T01:51:54.350978922+00:00
-- elapsed: 204ms
-- outcome: success
-- dialect: snowflake
-- node_id: seed.my_dbt_project.status_codes
-- query_id: 01c94bef-0002-73e2-0010-3ff600016fb2
-- desc: add_query adapter call
BEGIN;

-- created_at: 2026-12-25T01:51:54.353883147+00:00
-- finished_at: 2026-12-25T01:51:54.821872437+00:00
-- elapsed: 467ms
-- outcome: success
-- dialect: snowflake
-- node_id: seed.my_dbt_project.status_codes
-- query_id: 01c94bef-0002-73e2-0010-3ff600016fb6
-- desc: add_query adapter call
insert overwrite into DBT_LAB.DBT_DEV.status_codes (STATUS_CODE, STATUS_LABEL) values
            ('P','Pending'),('C','Complete'),('R','Refunded');

-- created_at: 2026-12-25T01:51:54.824843404+00:00
-- finished_at: 2026-12-25T01:51:55.033677667+00:00
-- elapsed: 208ms
-- outcome: success
-- dialect: snowflake
-- node_id: seed.my_dbt_project.status_codes
-- query_id: 01c94bef-0002-73bd-0000-00103ff66bc5
-- desc: add_query adapter call
COMMIT;

