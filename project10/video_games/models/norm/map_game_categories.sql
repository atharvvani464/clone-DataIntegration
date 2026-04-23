{{ config(tags=["norm_mapping"]) }}
with cat_sources as (
    select
        m.canonical_name as game_name,
        trim(cat) as category_name,
        p._data_source,
        p._load_time
    from {{ ref('stg_populat_steam_games') }} p
    join {{ source('computer_games_tmp', 'game_name_canonical_map') }} m
        on p.name = m.original_name,
    unnest(split(p.categories, ',')) as cat
    where p.categories is not null

    union distinct

    select
        m.canonical_name as game_name,
        trim(cat) as category_name,
        s._data_source,
        s._load_time
    from {{ ref('stg_steam_store_games') }} s
    join {{ source('computer_games_tmp', 'game_name_canonical_map') }} m
        on s.name = m.original_name,
    unnest(split(s.categories, ';')) as cat
    where s.categories is not null
)
select distinct
    d.game_id,
    cs.category_name,
    cs._data_source,
    cs._load_time
from cat_sources cs
join {{ ref('dim_games') }} d
    on cs.game_name = d.game_name
where cs.category_name is not null
  and trim(cs.category_name) != ''
