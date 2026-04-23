{{ config(tags=["mrt"]) }}

select
    g.game_name,
    n.meta_score as nintendo_internal_score,
    ext.vgchartz_score as external_market_score,
    ext.na_sales as north_america_sales
from {{ ref('dim_games') }} g
join {{ ref('fact_nintendo') }} n on g.game_id = n.game_id
join {{ ref('fact_vgsales_external') }} ext on g.game_id = ext.game_id
order by n.meta_score desc
