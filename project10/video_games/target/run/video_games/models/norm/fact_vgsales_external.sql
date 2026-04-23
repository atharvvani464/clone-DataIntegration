
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_norm`.`fact_vgsales_external`
      
    
    

    
    OPTIONS()
    as (
      
with base as (
    select distinct
        d.game_id,
        ve.Rank as rank,
        ve.NA_Sales as na_sales,
        ve.Other_Sales as other_sales,
        ve.VGChartz_Score as vgchartz_score,
        ve.Critic_Score as critic_score,
        cast(null as string) as _data_source,
        current_timestamp() as _load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_vgsales_external` ve
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on ve.Name = m.original_name
    join `dataintegration-484521`.`dbt_video_games_norm`.`dim_games` d
        on m.canonical_name = d.game_name
    where ve.Name is not null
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
  