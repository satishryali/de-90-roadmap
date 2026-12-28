with days as (
    select row_number() over (order by seq4()) - 1 as day_number
    from table(generator(rowcount => 10958))
)

select dateadd(day, day_number, '2020-01-01'::date) as date_day
from days
