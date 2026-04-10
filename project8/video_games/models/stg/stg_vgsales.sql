select *
from {{ source('video_games_raw', 'vgsales') }}
