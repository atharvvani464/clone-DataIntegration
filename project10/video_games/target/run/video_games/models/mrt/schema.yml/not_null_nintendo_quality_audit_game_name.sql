
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select game_name
from `dataintegration-484521`.`dbt_video_games_mrt`.`nintendo_quality_audit`
where game_name is null



  
  
      
    ) dbt_internal_test