
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_mrt`.`steam_hidden_gems`
      
    
    

    
    OPTIONS()
    as (
      

select
    g.game_name,
    s.positive_ratings,
    p.all_time_peak,
    p.current_players,
    round((s.positive_ratings / (s.positive_ratings + s.negative_ratings)) * 100, 2) as approval_rating
from `dataintegration-484521`.`dbt_video_games_norm`.`dim_games` g
join `dataintegration-484521`.`dbt_video_games_norm`.`fact_steam_store` s on g.game_id = s.game_id
join `dataintegration-484521`.`dbt_video_games_norm`.`fact_most_played` p on g.game_id = p.game_id
where s.positive_ratings > 1000
  and p.current_players < 500
order by approval_rating desc
    );
  