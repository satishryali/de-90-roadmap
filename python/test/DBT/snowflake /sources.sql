create schema if not exists DBT_LAB.RAW;

create table if not exists DBT_LAB.RAW.ORDERS_FEED (
    order_id integer,
    status_code varchar,
    loaded_at timestamp_ltz default current_timestamp()
);

insert into DBT_LAB.RAW.ORDERS_FEED (order_id, status_code)
values (101, 'C'), (102, 'P');

select * from dbt_lab.raw.orders_feed;