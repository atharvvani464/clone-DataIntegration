select *
from {{ source('video_games_raw', 'most_played_games') }}
