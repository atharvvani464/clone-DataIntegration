
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_stg`.`stg_steam_store_games`
      
    
    

    
    OPTIONS()
    as (
      select *
from `dataintegration-484521`.`computer_games_raw`.`steam_store_games`
    );
  