select *
from {{ source('video_games_raw', 'steam_store_games') }}
