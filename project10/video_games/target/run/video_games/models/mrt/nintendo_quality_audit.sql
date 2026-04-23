
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_mrt`.`nintendo_quality_audit`
      
    
    

    
    OPTIONS()
    as (
      

select
    g.game_name,
    n.meta_score as nintendo_internal_score,
    ext.vgchartz_score as external_market_score,
    ext.na_sales as north_america_sales
from `dataintegration-484521`.`dbt_video_games_norm`.`dim_games` g
join `dataintegration-484521`.`dbt_video_games_norm`.`fact_nintendo` n on g.game_id = n.game_id
join `dataintegration-484521`.`dbt_video_games_norm`.`fact_vgsales_external` ext on g.game_id = ext.game_id
order by n.meta_score desc
    );
  