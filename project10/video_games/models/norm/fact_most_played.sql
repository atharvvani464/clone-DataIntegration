{{ config(tags=["norm_fact"]) }}
with base as (
    select distinct
        d.game_id,
        cast(replace(cast(mp.No_ as string), ',', '') as int64) as rank,
        cast(replace(cast(mp.Current_ as string), ',', '') as int64) as current_players,
        cast(replace(cast(mp.Peak_24th as string), ',', '') as int64) as peak_24h_players,
        cast(replace(cast(mp.All_time_peak as string), ',', '') as int64) as all_time_peak,
        mp._data_source,
        mp._load_time
    from {{ ref('stg_most_played_games') }} mp
    join {{ source('computer_games_tmp', 'game_name_canonical_map') }} m
        on mp.Name = m.original_name
    join {{ ref('dim_games') }} d
        on m.canonical_name = d.game_name
    where mp.Name is not null
)
select * except (rn)
from (
    select
        *,
        row_number() over (partition by game_id order by _load_time desc) as rn
    from base
)
where rn = 1
