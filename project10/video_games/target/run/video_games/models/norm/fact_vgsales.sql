
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_norm`.`fact_vgsales`
      
    
    

    
    OPTIONS()
    as (
      
with base as (
    select distinct
        d.game_id,
        v.rank,
        v.vgchartz_score,
        v.critic_score,
        v.jp_sales,
        v.other_sales,
        v.vgchartzscore,
        v._data_source,
        v._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_vgsales` v
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on v.name = m.original_name
    join `dataintegration-484521`.`dbt_video_games_norm`.`dim_games` d
        on m.canonical_name = d.game_name
    where v.name is not null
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
  