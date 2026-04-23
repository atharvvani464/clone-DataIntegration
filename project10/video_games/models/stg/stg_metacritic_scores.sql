select *
from {{ source('video_games_raw', 'metacritic_scores') }}
