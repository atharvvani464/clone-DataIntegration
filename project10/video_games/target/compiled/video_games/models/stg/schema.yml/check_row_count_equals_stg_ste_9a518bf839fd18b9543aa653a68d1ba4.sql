
        select
            row_count
        from (
            select
                count(*) AS row_count
            from `dataintegration-484521`.`dbt_video_games_stg`.`stg_steam_store_games`
        )
        where row_count <> ( select count(*) from `dataintegration-484521`.`computer_games_raw`.`steam_store_games` )
