select *
from {{ source('video_games_raw', 'video_game_reviews') }}
