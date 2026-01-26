-- =====================================================
-- SPOTIFY DATA ANALYSIS - SQL QUERIES
-- =====================================================
-- Database: Spotify Dataset
-- Purpose: Exploratory Data Analysis and Business Questions

-- =====================================================
-- 1. EDA (EXPLORATORY DATA ANALYSIS)
-- =====================================================

-- Total number of tracks in the dataset
SELECT COUNT(*) AS total_tracks
FROM spotify_data;

-- Total number of unique artists
SELECT COUNT(DISTINCT Artist) AS unique_artists
FROM spotify_data;

-- Total number of unique albums
SELECT COUNT(DISTINCT Album) AS unique_albums
FROM spotify_data;

-- Album types distribution
SELECT Album_type, COUNT(*) AS count
FROM spotify_data
GROUP BY Album_type;

-- Basic statistics for numerical columns
SELECT 
    ROUND(AVG(Stream), 2) AS avg_stream,
    ROUND(AVG(Views), 2) AS avg_views,
    ROUND(AVG(Likes), 2) AS avg_likes,
    ROUND(AVG(Comments), 2) AS avg_comments,
    ROUND(AVG(Danceability), 4) AS avg_danceability,
    ROUND(AVG(Energy), 4) AS avg_energy,
    ROUND(AVG(Duration_min), 2) AS avg_duration_min
FROM spotify_data;

-- Count of official videos vs non-official
SELECT 
    official_video,
    COUNT(*) AS count
FROM spotify_data
GROUP BY official_video;

-- Count of licensed vs unlicensed tracks
SELECT 
    Licensed,
    COUNT(*) AS count
FROM spotify_data
GROUP BY Licensed;

-- =====================================================
-- 2. COUNT TOTAL TRACKS BY EACH ARTIST
-- =====================================================

SELECT 
    Artist,
    COUNT(*) AS total_tracks,
    ROUND(AVG(Stream), 2) AS avg_stream,
    MAX(Stream) AS highest_stream,
    SUM(Stream) AS total_stream
FROM spotify_data
GROUP BY Artist
ORDER BY total_tracks DESC;

-- =====================================================
-- 3. CALCULATE AVERAGE DANCEABILITY BY ALBUM
-- =====================================================

SELECT 
    Album,
    Artist,
    ROUND(AVG(Danceability), 4) AS avg_danceability,
    ROUND(MIN(Danceability), 4) AS min_danceability,
    ROUND(MAX(Danceability), 4) AS max_danceability,
    COUNT(*) AS track_count
FROM spotify_data
GROUP BY Album, Artist
ORDER BY avg_danceability DESC;

-- =====================================================
-- 4. FIND TOP 5 TRACKS WITH HIGHEST ENERGY VALUES
-- =====================================================

SELECT 
    Track,
    Artist,
    Album,
    Energy,
    Tempo,
    Duration_min
FROM spotify_data
ORDER BY Energy DESC
LIMIT 5;

-- =====================================================
-- 5. LIST TRACKS WITH OFFICIAL VIDEO - VIEWS AND LIKES
-- =====================================================

SELECT 
    Track,
    Artist,
    Album,
    Views,
    Likes,
    Channel,
    official_video,
    CASE 
        WHEN Views > 0 THEN ROUND((Likes / Views) * 100, 2) 
        ELSE 0 
    END AS like_percentage
FROM spotify_data
WHERE official_video = TRUE
ORDER BY Views DESC;

-- =====================================================
-- 6. TOTAL VIEWS FOR EACH ALBUM
-- =====================================================

SELECT 
    Album,
    Artist,
    COUNT(*) AS number_of_tracks,
    SUM(Views) AS total_views,
    ROUND(AVG(Views), 2) AS avg_views_per_track,
    MAX(Views) AS highest_views
FROM spotify_data
GROUP BY Album, Artist
ORDER BY total_views DESC;

-- =====================================================
-- 7. TRACKS STREAMED MORE ON SPOTIFY THAN YOUTUBE
-- =====================================================

-- This query compares streams on Spotify vs YouTube
-- Assuming Stream column includes Spotify streams
-- and we need to infer from most_playedon column

SELECT 
    Track,
    Artist,
    Album,
    Stream,
    Views,
    most_playedon,
    CASE 
        WHEN most_playedon = 'Spotify' THEN 'Primarily on Spotify'
        WHEN most_playedon = 'Youtube' THEN 'Primarily on YouTube'
        ELSE most_playedon
    END AS primary_platform
FROM spotify_data
WHERE most_playedon = 'Spotify'
ORDER BY Stream DESC;

-- Count by platform
SELECT 
    most_playedon,
    COUNT(*) AS track_count,
    ROUND(AVG(Stream), 2) AS avg_stream
FROM spotify_data
GROUP BY most_playedon
ORDER BY track_count DESC;

-- =====================================================
-- 8. TOP 3 MOST-VIEWED TRACKS FOR EACH ARTIST (WINDOW FUNCTIONS)
-- =====================================================

WITH ranked_tracks AS (
    SELECT 
        Artist,
        Track,
        Album,
        Views,
        Stream,
        ROW_NUMBER() OVER (PARTITION BY Artist ORDER BY Views DESC) AS view_rank
    FROM spotify_data
)
SELECT 
    Artist,
    Track,
    Album,
    Views,
    Stream,
    view_rank
FROM ranked_tracks
WHERE view_rank <= 3
ORDER BY Artist, view_rank;

-- =====================================================
-- 9. ENERGY RANGE (HIGHEST - LOWEST) FOR EACH ALBUM (WITH CLAUSE)
-- =====================================================

WITH energy_stats AS (
    SELECT 
        Album,
        Artist,
        MAX(Energy) AS max_energy,
        MIN(Energy) AS min_energy,
        COUNT(*) AS track_count
    FROM spotify_data
    GROUP BY Album, Artist
)
SELECT 
    Album,
    Artist,
    max_energy,
    min_energy,
    ROUND(max_energy - min_energy, 4) AS energy_range,
    track_count
FROM energy_stats
ORDER BY energy_range DESC;



-- =====================================================
-- 17. ADVANCED: ARTIST PERFORMANCE RANKING WITH PERCENTILES (WINDOW FUNCTIONS)
-- =====================================================

SELECT 
    Artist,
    SUM(Stream) AS total_stream,
    COUNT(*) AS track_count,
    ROUND(AVG(Views), 2) AS avg_views,
    RANK() OVER (ORDER BY SUM(Stream) DESC) AS stream_rank,
    DENSE_RANK() OVER (ORDER BY SUM(Stream) DESC) AS dense_stream_rank,
    PERCENT_RANK() OVER (ORDER BY SUM(Stream) DESC) AS stream_percentile,
    NTILE(4) OVER (ORDER BY SUM(Stream) DESC) AS stream_quartile
FROM spotify_data
GROUP BY Artist
HAVING COUNT(*) >= 3
ORDER BY stream_rank;

-- =====================================================
-- 18. ADVANCED: TRACK PERFORMANCE COMPARISON TO ARTIST AVERAGE (WINDOW FUNCTIONS + SUBQUERY)
-- =====================================================

WITH artist_stats AS (
    SELECT 
        Artist,
        AVG(Stream) AS artist_avg_stream,
        AVG(Views) AS artist_avg_views,
        STDDEV(Stream) AS stream_stddev
    FROM spotify_data
    GROUP BY Artist
)
SELECT 
    t.Track,
    t.Artist,
    t.Stream,
    a.artist_avg_stream,
    ROUND(t.Stream - a.artist_avg_stream, 0) AS stream_diff_from_avg,
    ROUND(((t.Stream - a.artist_avg_stream) / a.artist_avg_stream) * 100, 2) AS percent_diff,
    CASE 
        WHEN t.Stream > a.artist_avg_stream + (2 * a.stream_stddev) THEN 'Exceptional'
        WHEN t.Stream > a.artist_avg_stream THEN 'Above Average'
        ELSE 'Below Average'
    END AS performance_category
FROM spotify_data t
JOIN artist_stats a ON t.Artist = a.Artist
ORDER BY t.Artist, stream_diff_from_avg DESC;

-- =====================================================
-- 19. ADVANCED: STREAM GROWTH ANALYSIS ACROSS TRACKS (LAG & LEAD WINDOW FUNCTIONS)
-- =====================================================

WITH ranked_tracks AS (
    SELECT 
        Artist,
        Track,
        Stream,
        ROW_NUMBER() OVER (PARTITION BY Artist ORDER BY Stream DESC) AS track_rank,
        LAG(Stream) OVER (PARTITION BY Artist ORDER BY Stream DESC) AS prev_track_stream,
        LEAD(Stream) OVER (PARTITION BY Artist ORDER BY Stream DESC) AS next_track_stream
    FROM spotify_data
)
SELECT 
    Artist,
    Track,
    Stream,
    track_rank,
    prev_track_stream,
    ROUND(((Stream - prev_track_stream) / NULLIF(prev_track_stream, 0)) * 100, 2) AS growth_from_prev,
    next_track_stream,
    ROUND(((next_track_stream - Stream) / NULLIF(Stream, 0)) * 100, 2) AS growth_to_next
FROM ranked_tracks
WHERE track_rank <= 5
ORDER BY Artist, track_rank;

-- =====================================================
-- 20. ADVANCED: ENGAGEMENT SCORE WITH MULTIPLE METRICS (CTE + WINDOW FUNCTIONS)
-- =====================================================

WITH engagement_data AS (
    SELECT 
        Track,
        Artist,
        Album,
        Views,
        Likes,
        Comments,
        Stream,
        CASE WHEN Views > 0 THEN (Likes / Views) * 100 ELSE 0 END AS like_rate,
        CASE WHEN Views > 0 THEN (Comments / Views) * 1000 ELSE 0 END AS comments_per_k_views,
        CASE WHEN Likes > 0 THEN Comments / Likes ELSE 0 END AS comments_per_like
    FROM spotify_data
),
engagement_scores AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (ORDER BY like_rate DESC) AS like_rank,
        ROW_NUMBER() OVER (ORDER BY comments_per_k_views DESC) AS comment_rank,
        RANK() OVER (ORDER BY (like_rate + comments_per_k_views) DESC) AS overall_engagement_rank
    FROM engagement_data
)
SELECT 
    Track,
    Artist,
    Album,
    Views,
    Likes,
    Comments,
    ROUND(like_rate, 2) AS like_rate,
    ROUND(comments_per_k_views, 4) AS comments_per_k_views,
    like_rank,
    comment_rank,
    overall_engagement_rank
FROM engagement_scores
WHERE overall_engagement_rank <= 25
ORDER BY overall_engagement_rank;

-- =====================================================
-- 21. ADVANCED: FEATURE CONSISTENCY ANALYSIS (CTE + AGGREGATION + WINDOW FUNCTIONS)
-- =====================================================

WITH feature_analysis AS (
    SELECT 
        Artist,
        ROUND(AVG(Danceability), 4) AS avg_danceability,
        ROUND(STDDEV(Danceability), 4) AS dance_stddev,
        ROUND(AVG(Energy), 4) AS avg_energy,
        ROUND(STDDEV(Energy), 4) AS energy_stddev,
        ROUND(AVG(Valence), 4) AS avg_valence,
        ROUND(STDDEV(Valence), 4) AS valence_stddev,
        COUNT(*) AS track_count
    FROM spotify_data
    GROUP BY Artist
)
SELECT 
    Artist,
    track_count,
    avg_danceability,
    dance_stddev,
    avg_energy,
    energy_stddev,
    avg_valence,
    valence_stddev,
    ROUND((dance_stddev + energy_stddev + valence_stddev) / 3, 4) AS avg_feature_consistency,
    RANK() OVER (ORDER BY (dance_stddev + energy_stddev + valence_stddev) ASC) AS consistency_rank
FROM feature_analysis
WHERE track_count >= 3
ORDER BY avg_feature_consistency ASC;

-- =====================================================
-- 22. ADVANCED: RUNNING TOTALS AND MOVING AVERAGES (WINDOW FUNCTIONS)
-- =====================================================

WITH track_streams AS (
    SELECT 
        Artist,
        Track,
        Stream,
        Views,
        ROW_NUMBER() OVER (PARTITION BY Artist ORDER BY Stream DESC) AS track_num
    FROM spotify_data
)
SELECT 
    Artist,
    Track,
    Stream,
    Views,
    SUM(Stream) OVER (PARTITION BY Artist ORDER BY Stream DESC) AS cumulative_stream,
    ROUND(AVG(Stream) OVER (
        PARTITION BY Artist 
        ORDER BY Stream DESC 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3track,
    ROUND(AVG(Stream) OVER (
        PARTITION BY Artist 
        ORDER BY Stream DESC 
        ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_5track
FROM track_streams
WHERE track_num <= 10
ORDER BY Artist, track_num;

-- =====================================================
-- 23. ADVANCED: MULTI-LEVEL AGGREGATION WITH NESTED CTEs
-- =====================================================

WITH track_metrics AS (
    SELECT 
        Artist,
        Track,
        Album,
        Album_type,
        Stream,
        Views,
        Likes,
        Comments,
        Danceability,
        Energy,
        official_video,
        Licensed
    FROM spotify_data
),
artist_summary AS (
    SELECT 
        Artist,
        Album_type,
        COUNT(*) AS track_count,
        SUM(Stream) AS total_stream,
        ROUND(AVG(Stream), 2) AS avg_stream,
        ROUND(AVG(Views), 2) AS avg_views,
        ROUND(AVG(Likes), 2) AS avg_likes,
        SUM(CASE WHEN official_video = TRUE THEN 1 ELSE 0 END) AS official_video_count,
        SUM(CASE WHEN Licensed = TRUE THEN 1 ELSE 0 END) AS licensed_count
    FROM track_metrics
    GROUP BY Artist, Album_type
)
SELECT 
    Artist,
    Album_type,
    track_count,
    total_stream,
    avg_stream,
    avg_views,
    avg_likes,
    official_video_count,
    licensed_count,
    RANK() OVER (PARTITION BY Album_type ORDER BY total_stream DESC) AS stream_rank_by_type
FROM artist_summary
WHERE track_count >= 2
ORDER BY Album_type, stream_rank_by_type;

-- =====================================================
-- 24. ADVANCED: COHORT ANALYSIS WITH BINNING (SUBQUERY + CASE)
-- =====================================================

WITH stream_bins AS (
    SELECT 
        Track,
        Artist,
        Album,
        Stream,
        Views,
        Danceability,
        Energy,
        CASE 
            WHEN Stream >= 500000000 THEN 'Mega (500M+)'
            WHEN Stream >= 100000000 THEN 'Platinum (100M-500M)'
            WHEN Stream >= 10000000 THEN 'Gold (10M-100M)'
            ELSE 'Silver (<10M)'
        END AS stream_tier
    FROM spotify_data
)
SELECT 
    stream_tier,
    COUNT(*) AS track_count,
    ROUND(AVG(Stream), 0) AS avg_stream,
    ROUND(AVG(Views), 0) AS avg_views,
    ROUND(AVG(Danceability), 4) AS avg_danceability,
    ROUND(AVG(Energy), 4) AS avg_energy,
    ROUND(AVG(CASE WHEN Views > 0 THEN Danceability * Energy ELSE 0 END), 4) AS avg_feature_intensity
FROM stream_bins
GROUP BY stream_tier
ORDER BY stream_tier;

-- =====================================================
-- 25. ADVANCED: TIME-BASED RANKING AND PARTITIONING (WINDOW FUNCTIONS)
-- =====================================================

SELECT 
    Artist,
    Track,
    Album_type,
    Stream,
    Views,
    ROW_NUMBER() OVER (PARTITION BY Artist ORDER BY Stream DESC) AS artist_stream_rank,
    ROW_NUMBER() OVER (PARTITION BY Album_type ORDER BY Stream DESC) AS album_type_rank,
    ROW_NUMBER() OVER (ORDER BY Stream DESC) AS global_stream_rank,
    PERCENT_RANK() OVER (PARTITION BY Artist ORDER BY Stream DESC) AS artist_stream_percentile,
    PERCENT_RANK() OVER (ORDER BY Stream DESC) AS global_percentile
FROM spotify_data
WHERE Stream > (SELECT AVG(Stream) FROM spotify_data);

-- =====================================================
-- 26. ADVANCED: IDENTIFY TOP PERFORMERS IN EACH SEGMENT (CTE + WINDOW FUNCTIONS)
-- =====================================================

WITH segment_stats AS (
    SELECT 
        official_video,
        Licensed,
        Artist,
        Track,
        Stream,
        Views,
        ROW_NUMBER() OVER (
            PARTITION BY official_video, Licensed 
            ORDER BY Stream DESC
        ) AS rank_in_segment,
        RANK() OVER (
            PARTITION BY official_video, Licensed 
            ORDER BY Stream DESC
        ) AS dense_rank_in_segment
    FROM spotify_data
)
SELECT 
    official_video,
    Licensed,
    Artist,
    Track,
    Stream,
    Views,
    rank_in_segment,
    CASE 
        WHEN rank_in_segment = 1 THEN 'Top Performer'
        WHEN rank_in_segment <= 5 THEN 'Top 5'
        WHEN rank_in_segment <= 10 THEN 'Top 10'
        ELSE 'Other'
    END AS segment_performance
FROM segment_stats
WHERE rank_in_segment <= 10
ORDER BY official_video, Licensed, rank_in_segment;

-- =====================================================
-- 24. ADVANCED: DECILE ANALYSIS WITH WINDOW FUNCTIONS
-- =====================================================

WITH decile_data AS (
    SELECT 
        Track,
        Artist,
        Stream,
        Views,
        Likes,
        Comments,
        NTILE(10) OVER (ORDER BY Stream ASC) AS stream_decile,
        NTILE(10) OVER (ORDER BY Views ASC) AS views_decile,
        NTILE(10) OVER (ORDER BY Likes ASC) AS likes_decile
    FROM spotify_data
)
SELECT 
    stream_decile,
    COUNT(*) AS track_count,
    ROUND(AVG(Stream), 0) AS avg_stream,
    ROUND(MIN(Stream), 0) AS min_stream,
    ROUND(MAX(Stream), 0) AS max_stream,
    ROUND(AVG(Views), 0) AS avg_views,
    ROUND(AVG(Likes), 0) AS avg_likes
FROM decile_data
GROUP BY stream_decile
ORDER BY stream_decile;

-- =====================================================
-- 25. ADVANCED: COMPLEX AGGREGATION WITH MULTIPLE FILTERS (SUBQUERY)
-- =====================================================

SELECT 
    Artist,
    (SELECT COUNT(*) FROM spotify_data WHERE Artist = main.Artist) AS total_tracks,
    (SELECT COUNT(*) FROM spotify_data WHERE Artist = main.Artist AND official_video = TRUE) AS official_videos,
    (SELECT COUNT(*) FROM spotify_data WHERE Artist = main.Artist AND Licensed = TRUE) AS licensed_tracks,
    (SELECT ROUND(SUM(Stream) / COUNT(*), 2) FROM spotify_data WHERE Artist = main.Artist) AS avg_stream_per_track,
    (SELECT MAX(Stream) FROM spotify_data WHERE Artist = main.Artist) AS highest_stream_track,
    (SELECT ROUND(SUM(Views) / COUNT(*), 2) FROM spotify_data WHERE Artist = main.Artist) AS avg_views_per_track
FROM spotify_data main
GROUP BY Artist
ORDER BY avg_stream_per_track DESC
LIMIT 20;

-- =====================================================
-- 26. ADVANCED: CORRELATION ANALYSIS WITH AGGREGATION (SUBQUERY + WINDOW)
-- =====================================================

WITH normalized_data AS (
    SELECT 
        Artist,
        Track,
        Stream,
        Views,
        Likes,
        Comments,
        Energy,
        Danceability,
        Valence,
        (Stream - (SELECT AVG(Stream) FROM spotify_data)) / NULLIF((SELECT STDDEV(Stream) FROM spotify_data), 0) AS normalized_stream,
        (Views - (SELECT AVG(Views) FROM spotify_data)) / NULLIF((SELECT STDDEV(Views) FROM spotify_data), 0) AS normalized_views,
        (Energy - (SELECT AVG(Energy) FROM spotify_data)) / NULLIF((SELECT STDDEV(Energy) FROM spotify_data), 0) AS normalized_energy
    FROM spotify_data
)
SELECT 
    Artist,
    ROUND(AVG(normalized_stream * normalized_views), 4) AS stream_views_correlation,
    ROUND(AVG(normalized_stream * normalized_energy), 4) AS stream_energy_correlation,
    COUNT(*) AS track_count,
    RANK() OVER (ORDER BY ABS(AVG(normalized_stream * normalized_energy)) DESC) AS energy_correlation_rank
FROM normalized_data
GROUP BY Artist
HAVING COUNT(*) >= 3
ORDER BY energy_correlation_rank;

-- =====================================================
-- ADDITIONAL USEFUL QUERIES
-- =====================================================

-- Artists with most viral tracks (high likes relative to views)
SELECT 
    Artist,
    COUNT(*) AS track_count,
    ROUND(AVG(CASE WHEN Views > 0 THEN (Likes / Views) * 100 ELSE 0 END), 2) AS avg_like_rate,
    SUM(Likes) AS total_likes,
    SUM(Views) AS total_views
FROM spotify_data
GROUP BY Artist
HAVING COUNT(*) >= 5
ORDER BY avg_like_rate DESC
LIMIT 15;

-- =====================================================
-- END OF ADVANCED ANALYSIS
-- =====================================================
