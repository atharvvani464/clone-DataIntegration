
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_stg`.`stg_video_game_reviews`
      
    
    

    
    OPTIONS()
    as (
      select *
from `dataintegration-484521`.`computer_games_raw`.`video_game_reviews`
    );
  