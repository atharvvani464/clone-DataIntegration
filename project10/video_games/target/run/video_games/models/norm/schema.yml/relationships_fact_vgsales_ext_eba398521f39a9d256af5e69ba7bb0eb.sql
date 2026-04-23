
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with child as (
    select game_id as from_field
    from `dataintegration-484521`.`dbt_video_games_norm`.`fact_vgsales_external`
    where game_id is not null
),

parent as (
    select game_id as to_field
    from `dataintegration-484521`.`dbt_video_games_norm`.`dim_games`
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



  
  
      
    ) dbt_internal_test