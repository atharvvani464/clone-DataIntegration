select *
from {{ source('video_games_raw', 'populat_steam_games') }}
