
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  




with validation_errors as (

    select
        game_id, developer_name
    from `dataintegration-484521`.`dbt_video_games_norm`.`map_game_developers`
    group by game_id, developer_name
    having count(*) > 1

)

select *
from validation_errors


  
  
      
    ) dbt_internal_test