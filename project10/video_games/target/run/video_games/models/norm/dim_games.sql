
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_norm`.`dim_games`
      
    
    

    
    OPTIONS()
    as (
      with canonical_names as (
    select distinct canonical_name as game_name
    from `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map`
),
vgsales_attrs as (
    select
        m.canonical_name as game_name,
        v.basename,
        cast(v.year as int64) as original_release_year,
        v.genre,
        v.esrb_rating,
        v.platform,
        v.publisher,
        v._data_source,
        v._load_time,
        row_number() over (partition by m.canonical_name order by v._load_time desc) as rn
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_vgsales` v
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on v.name = m.original_name
),
nintendo_attrs as (
    select
        m.canonical_name as game_name,
        cast(null as string) as basename,
        cast(null as int64) as original_release_year,
        split(n.genres, ',')[safe_offset(0)] as genre,
        n.esrb_rating,
        n.platform,
        cast(null as string) as publisher,
        n._data_source,
        n._load_time,
        cast(null as date) as original_release_date,
        row_number() over (partition by m.canonical_name order by n._load_time desc) as rn
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_nintendo_games` n
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on n.title = m.original_name
),
steam_attrs as (
    select
        m.canonical_name as game_name,
        cast(null as string) as basename,
        extract(year from safe.parse_date('%Y-%m-%d', s.release_date)) as original_release_year,
        split(s.genres, ';')[safe_offset(0)] as genre,
        cast(null as string) as esrb_rating,
        s.platforms as platform,
        s.publisher,
        s._data_source,
        s._load_time,
        safe.parse_date('%Y-%m-%d', s.release_date) as original_release_date,
        row_number() over (partition by m.canonical_name order by s._load_time desc) as rn
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_steam_store_games` s
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on s.name = m.original_name
),
combined as (
    select
        cn.game_name,
        coalesce(v.basename, cn.game_name) as basename,
        coalesce(n.original_release_date, s.original_release_date) as original_release_date,
        coalesce(v.original_release_year, n.original_release_year, s.original_release_year) as original_release_year,
        coalesce(v.platform, n.platform, s.platform) as platform,
        coalesce(v.genre, n.genre, s.genre) as genre,
        coalesce(v.esrb_rating, n.esrb_rating) as esrb_rating,
        coalesce(v.publisher, s.publisher) as publisher,
        coalesce(v._data_source, n._data_source, s._data_source) as _data_source,
        coalesce(v._load_time, n._load_time, s._load_time) as _load_time
    from canonical_names cn
    left join vgsales_attrs v on cn.game_name = v.game_name and v.rn = 1
    left join nintendo_attrs n on cn.game_name = n.game_name and n.rn = 1
    left join steam_attrs s on cn.game_name = s.game_name and s.rn = 1
)
select
    row_number() over (order by game_name) as game_id,
    game_name,
    basename,
    original_release_date,
    original_release_year,
    platform,
    genre,
    esrb_rating,
    publisher,
    _data_source,
    _load_time
from combined
    );
  