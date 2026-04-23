{{ config(tags=["norm_fact"]) }}
with base as (
    select distinct
        d.game_id,
        n.meta_score,
        n.user_score,
        n._data_source,
        n._load_time
    from {{ ref('stg_nintendo_games') }} n
    join {{ source('computer_games_tmp', 'game_name_canonical_map') }} m
        on n.title = m.original_name
    join {{ ref('dim_games') }} d
        on m.canonical_name = d.game_name
    where n.title is not null
)
select * except (rn)
from (
    select
        *,
        row_number() over (partition by game_id order by _load_time desc) as rn
    from base
)
where rn = 1
