
  
    

    create or replace table `dataintegration-484521`.`dbt_video_games_norm`.`map_game_developers`
      
    
    

    
    OPTIONS()
    as (
      
with dev_sources as (
    select
        m.canonical_name as game_name,
        trim(dev) as developer_name,
        n._data_source,
        n._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_nintendo_games` n
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on n.title = m.original_name,
    unnest(split(n.developers, ',')) as dev
    where n.developers is not null

    union distinct

    select
        m.canonical_name as game_name,
        trim(dev) as developer_name,
        p._data_source,
        p._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_populat_steam_games` p
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on p.name = m.original_name,
    unnest(split(p.developers, ',')) as dev
    where p.developers is not null

    union distinct

    select
        m.canonical_name as game_name,
        trim(dev) as developer_name,
        s._data_source,
        s._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_steam_store_games` s
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on s.name = m.original_name,
    unnest(split(s.developer, ';')) as dev
    where s.developer is not null

    union distinct

    select
        m.canonical_name as game_name,
        trim(v.developer) as developer_name,
        v._data_source,
        v._load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_vgsales` v
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on v.name = m.original_name
    where v.developer is not null

    union distinct

    select
        m.canonical_name as game_name,
        trim(ve.Developer) as developer_name,
        cast(null as string) as _data_source,
        current_timestamp() as _load_time
    from `dataintegration-484521`.`dbt_video_games_stg`.`stg_vgsales_external` ve
    join `dataintegration-484521`.`computer_games_tmp`.`game_name_canonical_map` m
        on ve.Name = m.original_name
    where ve.Developer is not null
),
deduped as (
    select
        d.game_id,
        trim(ds.developer_name) as developer_name,
        ds._data_source,
        ds._load_time,
        row_number() over (
            partition by d.game_id, lower(trim(ds.developer_name))
            order by ds._load_time desc
        ) as rn
    from dev_sources ds
    join `dataintegration-484521`.`dbt_video_games_norm`.`dim_games` d
        on ds.game_name = d.game_name
    where ds.developer_name is not null
      and trim(ds.developer_name) != ''
)
select
    game_id,
    developer_name,
    _data_source,
    _load_time
from deduped
where rn = 1
    );
  