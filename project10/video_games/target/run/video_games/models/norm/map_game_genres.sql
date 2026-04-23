
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_norm`.`map_game_genres`
      
    
    

    
    OPTIONS()
    as (
      
with genre_sources as (
    select
        m.canonical_name as game_name,
        trim(genre) as genre_name,
        n._data_source,
        n._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_nintendo_games` n
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on n.title = m.original_name,
    unnest(split(n.genres, ',')) as genre
    where n.genres is not null

    union distinct

    select
        m.canonical_name as game_name,
        trim(genre) as genre_name,
        s._data_source,
        s._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_steam_store_games` s
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on s.name = m.original_name,
    unnest(split(s.genres, ';')) as genre
    where s.genres is not null

    union distinct

    select
        m.canonical_name as game_name,
        trim(genre) as genre_name,
        p._data_source,
        p._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_populat_steam_games` p
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on p.name = m.original_name,
    unnest(split(p.genres, ',')) as genre
    where p.genres is not null

    union distinct

    select
        m.canonical_name as game_name,
        trim(v.genre) as genre_name,
        v._data_source,
        v._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_vgsales` v
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on v.name = m.original_name
    where v.genre is not null

    union distinct

    select
        m.canonical_name as game_name,
        trim(ve.Genre) as genre_name,
        cast(null as string) as _data_source,
        current_timestamp() as _load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_vgsales_external` ve
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on ve.Name = m.original_name
    where ve.Genre is not null
),
deduped as (
    select
        d.game_id,
        trim(gs.genre_name) as genre_name,
        gs._data_source,
        gs._load_time,
        row_number() over (
            partition by d.game_id, lower(trim(gs.genre_name))
            order by gs._load_time desc
        ) as rn
    from genre_sources gs
    join `dataintegration-484521`.`dbt_video_games_norm`.`dim_games` d
        on gs.game_name = d.game_name
    where gs.genre_name is not null
      and trim(gs.genre_name) != ''
)
select
    game_id,
    genre_name,
    _data_source,
    _load_time
from deduped
where rn = 1
    );
  