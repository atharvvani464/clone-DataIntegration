
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select developer_name
from `dataintegration-484521`.`dbt_video_games_norm`.`map_game_developers`
where developer_name is null



  
  
      
    ) dbt_internal_test