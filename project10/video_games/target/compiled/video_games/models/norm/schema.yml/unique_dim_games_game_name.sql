
    
    

with dbt_test__target as (

  select game_name as unique_field
  from `dataintegration-484521`.`dbt_video_games_norm`.`dim_games`
  where game_name is not null

)

select
    unique_field,
    count(*) as n_records

from dbt_test__target
group by unique_field
having count(*) > 1


