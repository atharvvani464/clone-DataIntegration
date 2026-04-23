
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_mrt`.`platform_investment_roi`
      
    
    

    
    OPTIONS()
    as (
      

select
    g.platform,
    round(avg(m.metascore), 2) as avg_metascore,
    round(sum(ext.na_sales + s.jp_sales + s.other_sales), 2) as total_global_sales_millions,
    count(distinct g.game_id) as games_analyzed
from `dataintegration-484521`.`dbt_video_games_norm`.`dim_games` g
join `dataintegration-484521`.`dbt_video_games_norm`.`fact_metacritic` m on g.game_id = m.game_id
join `dataintegration-484521`.`dbt_video_games_norm`.`fact_vgsales` s on g.game_id = s.game_id
join `dataintegration-484521`.`dbt_video_games_norm`.`fact_vgsales_external` ext on g.game_id = ext.game_id
where g.genre = 'Role-Playing'
group by 1
having total_global_sales_millions > 0
order by total_global_sales_millions desc
    );
  