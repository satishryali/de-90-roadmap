-- Run in the DBT_LAB database with the lab ingestion role or database owner.
use database DBT_LAB;
alter session set timezone = 'UTC';

create schema if not exists RETAIL_RAW;

create table if not exists RETAIL_RAW.ORDERS_FEED (
    ingestion_id varchar not null,
    order_id number(38, 0) not null,
    order_version number(38, 0) not null,
    customer_id number(38, 0) not null,
    order_at timestamp_ntz not null,
    status_code varchar not null,
    loaded_at timestamp_ntz not null default sysdate()
);

create table if not exists RETAIL_RAW.ORDER_ITEMS_FEED (
    item_id number(38, 0) not null,
    order_id number(38, 0) not null,
    quantity number(38, 0) not null,
    unit_price number(18, 2) not null,
    loaded_at timestamp_ntz not null default sysdate()
);

create table if not exists RETAIL_RAW.PAYMENT_EVENTS_FEED (
    ingestion_id varchar not null,
    payment_event_id varchar not null,
    order_id number(38, 0) not null,
    event_type varchar not null,
    event_at timestamp_ntz not null,
    amount number(18, 2) not null,
    loaded_at timestamp_ntz not null default sysdate()
);

create table if not exists RETAIL_RAW.CUSTOMERS_FEED (
    customer_id number(38, 0) not null,
    tier varchar not null,
    updated_at timestamp_ntz not null default sysdate()
);
