
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_mrt`.`developer_genre_quality_trends`
      
    
    

    
    OPTIONS()
    as (
      

select
    d.developer_name,
    gen.genre_name,
    count(distinct d.game_id) as games_released,
    round(avg(m.metascore), 2) as avg_metascore,
    max(m.metascore) as best_performing_score
from `dataintegration-484521`.`dbt_video_games_norm`.`map_game_developers` d
join `dataintegration-484521`.`dbt_video_games_norm`.`map_game_genres` gen on d.game_id = gen.game_id
join `dataintegration-484521`.`dbt_video_games_norm`.`fact_metacritic` m on d.game_id = m.game_id
group by 1, 2
having games_released > 1
order by avg_metascore desc
    );
  