select *
from {{ source('video_games_raw', 'nintendo_games') }}
