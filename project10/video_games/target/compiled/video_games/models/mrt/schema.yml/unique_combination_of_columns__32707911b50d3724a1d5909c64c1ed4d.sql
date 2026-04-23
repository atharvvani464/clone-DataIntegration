




with validation_errors as (

    select
        developer_name, genre_name
    from `dataintegration-484521`.`dbt_video_games_mrt`.`developer_genre_quality_trends`
    group by developer_name, genre_name
    having count(*) > 1

)

select *
from validation_errors

