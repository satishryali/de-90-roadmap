-- Example administrator commands for the simulated production target.
-- Create the lab roles and assign them to approved users before running this file.
use database DBT_LAB;

create schema if not exists RETAIL_BUILD;
create schema if not exists RETAIL_BUILD_STAGING;
create schema if not exists RETAIL_BUILD_MARTS;
create schema if not exists RETAIL_RELEASES;
create schema if not exists RETAIL_PUBLISHED;

grant usage on database DBT_LAB to role RETAIL_TRANSFORMER;
grant usage on warehouse DBT_LAB_WH to role RETAIL_TRANSFORMER;
grant usage on schema RETAIL_RAW to role RETAIL_TRANSFORMER;
grant select on all tables in schema RETAIL_RAW to role RETAIL_TRANSFORMER;
grant select on future tables in schema RETAIL_RAW to role RETAIL_TRANSFORMER;

grant usage, create table, create view on schema RETAIL_BUILD to role RETAIL_TRANSFORMER;
grant usage, create table, create view on schema RETAIL_BUILD_STAGING to role RETAIL_TRANSFORMER;
grant usage, create table, create view on schema RETAIL_BUILD_MARTS to role RETAIL_TRANSFORMER;
grant usage, create table on schema RETAIL_RELEASES to role RETAIL_TRANSFORMER;
grant usage, create view on schema RETAIL_PUBLISHED to role RETAIL_TRANSFORMER;

grant usage on database DBT_LAB to role RETAIL_REPORTER;
grant usage on warehouse DBT_LAB_WH to role RETAIL_REPORTER;
grant usage on schema RETAIL_PUBLISHED to role RETAIL_REPORTER;
grant select on future views in schema RETAIL_PUBLISHED to role RETAIL_REPORTER;
