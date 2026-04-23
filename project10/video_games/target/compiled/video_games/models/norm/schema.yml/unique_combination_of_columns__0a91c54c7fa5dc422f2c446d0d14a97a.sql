




with validation_errors as (

    select
        game_id, category_name
    from `dataintegration-484521`.`dbt_video_games_norm`.`map_game_categories`
    group by game_id, category_name
    having count(*) > 1

)

select *
from validation_errors

