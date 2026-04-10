
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_stg`.`stg_vgsales_external`
      
    
    

    
    OPTIONS()
    as (
      select *
from `dataintegration-484521`.`computer_games_raw`.`vgsales_external`
    );
  