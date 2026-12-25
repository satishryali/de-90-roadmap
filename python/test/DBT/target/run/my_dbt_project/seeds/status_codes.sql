 -- noqa: Should accept a string instead of a integer
    
    
    ;
    -- dbt seed --
    
            insert overwrite into DBT_LAB.DBT_DEV.status_codes (STATUS_CODE, STATUS_LABEL) values
            (%s,%s),(%s,%s),(%s,%s)
        

;
  