
        select
            row_count
        from (
            select
                count(*) AS row_count
            from `dataintegration-484521`.`dbt_video_games_stg`.`stg_video_game_reviews`
        )
        where row_count <> ( select count(*) from `dataintegration-484521`.`computer_games_raw`.`video_game_reviews` )
