
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select game_id
from `dataintegration-484521`.`dbt_video_games_norm`.`fact_popular_steam`
where game_id is null



  
  
      
    ) dbt_internal_test