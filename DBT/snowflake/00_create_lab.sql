-- Optional: run only when provisioning the lab and its warehouse for the first time.
create database if not exists DBT_LAB;

create warehouse if not exists DBT_LAB_WH
    warehouse_size = 'XSMALL'
    auto_suspend = 60
    auto_resume = true
    initially_suspended = true;
