
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_norm`.`fact_popular_steam`
      
    
    

    
    OPTIONS()
    as (
      
with base as (
    select distinct
        d.game_id,
        p.name,
        split(p.tags, ',') as tags,
        safe_cast(p.price as float64) as price,
        p._data_source,
        p._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_populat_steam_games` p
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on p.name = m.original_name
    join `dataintegration-484521`.`dbt_video_games_norm`.`dim_games` d
        on m.canonical_name = d.game_name
    where p.name is not null
)
select * except (rn)
from (
    select
        *,
        row_number() over (partition by game_id order by _load_time desc) as rn
    from base
)
where rn = 1
    );
  