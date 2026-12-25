
  create or replace   view DBT_LAB.DBT_DEV.stg_source_orders
  
  
  
  
  as (
    select * from DBT_LAB.RAW.ORDERS_FEED
  );

