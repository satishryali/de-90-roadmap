use role SYSADMIN;

create database if not exists DBT_LAB;
create schema if not exists DBT_LAB.DBT_DEV;

create warehouse if not exists DBT_LAB_WH
    warehouse_size = 'XSMALL'
    auto_suspend = 60
    auto_resume = true
    initially_suspended = true;

select current_organization_name() || '-' || current_account_name()
    as dbt_account;