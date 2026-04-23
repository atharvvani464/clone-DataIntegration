{{ config(tags=["norm_fact"]) }}
with base as (
    select distinct
        d.game_id,
        s.appid as app_id,
        cast(s.english as boolean) as is_english,
        s.required_age,
        s.positive_ratings,
        s.negative_ratings,
        s.price,
        s._data_source,
        s._load_time
    from {{ ref('stg_steam_store_games') }} s
    join {{ source('computer_games_tmp', 'game_name_canonical_map') }} m
        on s.name = m.original_name
    join {{ ref('dim_games') }} d
        on m.canonical_name = d.game_name
    where s.name is not null
)
select * except (rn)
from (
    select
        *,
        row_number() over (partition by game_id order by _load_time desc) as rn
    from base
)
where rn = 1
