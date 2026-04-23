
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_norm`.`fact_metacritic`
      
    
    

    
    OPTIONS()
    as (
      
with base as (
    select distinct
        d.game_id,
        mc.metascore,
        safe_cast(mc.userscore as float64) as userscore,
        mc.date as link,
        mc._data_source,
        mc._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_metacritic_scores` mc
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on mc.name = m.original_name
    join `dataintegration-484521`.`dbt_video_games_norm`.`dim_games` d
        on m.canonical_name = d.game_name
    where mc.name is not null
)
select * except (rn)
from (
    select
        *,
        row_number() over (partition by game_id order by metascore desc) as rn
    from base
)
where rn = 1
    );
  