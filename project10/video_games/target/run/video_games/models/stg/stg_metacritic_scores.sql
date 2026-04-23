
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_stg`.`stg_metacritic_scores`
      
    
    

    
    OPTIONS()
    as (
      select *
from `dataintegration-484521`.`computer_games_raw`.`metacritic_scores`
    );
  