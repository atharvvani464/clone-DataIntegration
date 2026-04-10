
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
        select
            row_count
        from (
            select
                count(*) AS row_count
            from `dataintegration-484521`.`dbt_video_games_stg`.`stg_populat_steam_games`
        )
        where row_count <> ( select count(*) from `dataintegration-484521`.`computer_games_raw`.`populat_steam_games` )

  
  
      
    ) dbt_internal_test