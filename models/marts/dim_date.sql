with numbers as (
    select top (1096)
        row_number() over (order by (select null)) - 1 as n
    from sys.all_objects a
    cross join sys.all_objects b
),

days as (
    select cast(dateadd(day, n, '2016-01-01') as date) as date_day
    from numbers
)

select
    year(date_day) * 10000 + month(date_day) * 100 + day(date_day) as date_key,
    date_day,
    year(date_day)                                                  as year_num,
    datepart(quarter, date_day)                                     as quarter_num,
    month(date_day)                                                 as month_num,
    datename(month, date_day)                                       as month_name,
    convert(char(7), date_day, 126)                                 as year_month,
    (datediff(day, '2000-01-03', date_day) % 7) + 1                 as weekday_num,
    datename(weekday, date_day)                                     as weekday_name,
    case
        when (datediff(day, '2000-01-03', date_day) % 7) + 1 in (6, 7) then 1
        else 0
    end                                                             as is_weekend
from days
