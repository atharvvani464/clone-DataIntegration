
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select platform
from `dataintegration-484521`.`dbt_video_games_mrt`.`platform_investment_roi`
where platform is null



  
  
      
    ) dbt_internal_test