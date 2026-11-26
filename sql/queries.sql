  
  -- total wins of teams:
SELECT t.team_name, COUNT(*) AS total_wins
FROM matches m
JOIN teams t ON m.winner_id = t.team_id
GROUP BY t.team_name
ORDER BY total_wins DESC;

-- top 10 runs scorer:
SELECT p.player_name, SUM(d.runs_scored) AS total_runs
FROM deliveries d
JOIN players p ON d.batter_id = p.player_id
GROUP BY p.player_name
ORDER BY total_runs DESC
LIMIT 10;

SET SQL_SAFE_UPDATES = 0;

TRUNCATE TABLE deliveries;

LOAD DATA LOCAL INFILE 'C:/Users/hp/Desktop/sql project/deliveries_clean.csv'
INTO TABLE deliveries
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(match_id, batting_team_id, over_number, batter_id, bowler_id, runs_scored, total_runs, @player_out_id, @wicket_type)
SET
  player_out_id = NULLIF(@player_out_id, ''),
  wicket_type = NULLIF(@wicket_type, '');
  
  SELECT wicket_type, COUNT(*) 
FROM deliveries 
GROUP BY wicket_type 
ORDER BY COUNT(*) DESC;

-- top 10 wicket takers:
SELECT p.player_name, COUNT(*) AS wickets
FROM deliveries d
JOIN players p ON d.bowler_id = p.player_id
WHERE d.wicket_type IS NOT NULL
  AND d.wicket_type NOT IN ('run out')   -- run out bowler ka wicket nahi hota
GROUP BY p.player_name
ORDER BY wickets DESC
LIMIT 10;

--  Venue-wise total matches:
 SELECT v.venue_name, v.city, COUNT(DISTINCT m.match_id) AS matches_played
FROM matches m
JOIN venues v ON m.venue_id = v.venue_id
GROUP BY v.venue_name, v.city
ORDER BY matches_played DESC;

-- Toss and Match Impact:
SELECT
    COUNT(*) AS total_matches,
    SUM(CASE WHEN toss_winner_id = winner_id THEN 1 ELSE 0 END) AS toss_and_match_won
FROM matches
WHERE winner_id IS NOT NULL;

-- batters ranking by runs scored:
SELECT
    p.player_name,
    SUM(d.runs_scored) AS total_runs,
    RANK() OVER (ORDER BY SUM(d.runs_scored) DESC ) AS run_rank
FROM deliveries d
JOIN players p ON d.batter_id = p.player_id
GROUP BY p.player_name
limit 15;

-- over by over runs scored(cumulative total):
SELECT
    match_id,
    batting_team_id,
    over_number,
    SUM(total_runs) AS runs_this_over,
    SUM(SUM(total_runs)) OVER (
        PARTITION BY match_id, batting_team_id
        ORDER BY over_number
    ) AS running_total
FROM deliveries
GROUP BY match_id, batting_team_id, over_number
ORDER BY match_id, over_number;

-- top 5 batters with highest strike rate:
WITH batter_stats AS (
    SELECT
        p.player_name,
        SUM(d.runs_scored) AS total_runs,
        COUNT(*) AS balls_faced
    FROM deliveries d
    JOIN players p ON d.batter_id = p.player_id
    GROUP BY p.player_name
    HAVING balls_faced >= 60          -- qualifying criteria
)
SELECT
    player_name,
    total_runs,
    balls_faced,
    ROUND(total_runs * 100.0 / balls_faced, 2) AS strike_rate
FROM batter_stats
ORDER BY strike_rate DESC
LIMIT 5;

with batter_match_runs AS(
 SELECT
        d.match_id,
        p.player_name,
        SUM(d.runs_scored) AS runs,
        ROW_NUMBER() OVER (PARTITION BY d.match_id ORDER BY SUM(d.runs_scored) DESC) AS rn
    FROM deliveries d
    JOIN players p ON d.batter_id = p.player_id
    GROUP BY d.match_id, p.player_name)
    select match_id, player_name,runs from batter_match_runs where rn=1  order by match_id;