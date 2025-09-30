-- NBA Database Queries
-- Collection of SQL queries demonstrating various skills from basic to advanced

-- ============================================
-- BASIC QUERIES (SELECT, WHERE, ORDER BY)
-- ============================================

-- 1. Get all players from the Lakers
SELECT first_name, last_name, position, jersey_number
FROM players
WHERE team_id = 1;

-- 2. Find all teams in the Western Conference
SELECT team_name, city, division
FROM teams
WHERE conference = 'West'
ORDER BY team_name;

-- 3. List all players making over $40 million
SELECT first_name, last_name, salary
FROM players
WHERE salary > 40000000
ORDER BY salary DESC;

-- 4. Get all games played in October 2023
SELECT game_id, game_date, home_team_id, away_team_id, home_score, away_score
FROM games
WHERE game_date BETWEEN '2023-10-01' AND '2023-10-31'
ORDER BY game_date;

-- 5. Find all centers (C) taller than 82 inches
SELECT first_name, last_name, height_inches, team_id
FROM players
WHERE position = 'C' AND height_inches > 82
ORDER BY height_inches DESC;


-- ============================================
-- INTERMEDIATE QUERIES (JOINS, AGGREGATIONS)
-- ============================================

-- 6. Get player names with their team names
SELECT p.first_name, p.last_name, p.position, t.team_name, t.city
FROM players p
JOIN teams t ON p.team_id = t.team_id
ORDER BY t.team_name, p.last_name;

-- 7. Calculate average salary by position
SELECT position,
       COUNT(*) as player_count,
       ROUND(AVG(salary), 2) as avg_salary,
       ROUND(MIN(salary), 2) as min_salary,
       ROUND(MAX(salary), 2) as max_salary
FROM players
GROUP BY position
ORDER BY avg_salary DESC;

-- 8. Count players per team
SELECT t.team_name, COUNT(p.player_id) as player_count
FROM teams t
LEFT JOIN players p ON t.team_id = p.team_id
GROUP BY t.team_name
ORDER BY player_count DESC, t.team_name;

-- 9. Find games with score differences greater than 10 points
SELECT g.game_date,
       ht.team_name as home_team,
       g.home_score,
       at.team_name as away_team,
       g.away_score,
       ABS(g.home_score - g.away_score) as point_difference
FROM games g
JOIN teams ht ON g.home_team_id = ht.team_id
JOIN teams at ON g.away_team_id = at.team_id
WHERE ABS(g.home_score - g.away_score) > 10
ORDER BY point_difference DESC;

-- 10. Average points per player in all games
SELECT p.first_name, p.last_name, t.team_name,
       COUNT(gs.game_id) as games_played,
       ROUND(AVG(gs.points), 1) as avg_points,
       ROUND(AVG(gs.rebounds), 1) as avg_rebounds,
       ROUND(AVG(gs.assists), 1) as avg_assists
FROM players p
JOIN game_stats gs ON p.player_id = gs.player_id
JOIN teams t ON p.team_id = t.team_id
GROUP BY p.player_id, p.first_name, p.last_name, t.team_name
ORDER BY avg_points DESC;


-- ============================================
-- ADVANCED QUERIES (SUBQUERIES, CTEs, WINDOW FUNCTIONS)
-- ============================================

-- 11. Find players who scored above their team's average
SELECT p.first_name, p.last_name, gs.points, team_avg.avg_team_points
FROM players p
JOIN game_stats gs ON p.player_id = gs.player_id
JOIN (
    SELECT team_id, AVG(points) as avg_team_points
    FROM game_stats
    GROUP BY team_id
) team_avg ON gs.team_id = team_avg.team_id
WHERE gs.points > team_avg.avg_team_points
ORDER BY gs.points DESC;

-- 12. Top 5 highest scoring games by individual players
SELECT p.first_name || ' ' || p.last_name as player_name,
       t.team_name,
       g.game_date,
       gs.points,
       gs.rebounds,
       gs.assists
FROM game_stats gs
JOIN players p ON gs.player_id = p.player_id
JOIN teams t ON gs.team_id = t.team_id
JOIN games g ON gs.game_id = g.game_id
ORDER BY gs.points DESC
LIMIT 5;

-- 13. Calculate player efficiency rating (PER) - simplified version
-- Formula: (Points + Rebounds + Assists + Steals + Blocks - Turnovers) / Games Played
SELECT p.first_name, p.last_name, t.team_name,
       COUNT(gs.game_id) as games,
       ROUND(AVG(gs.points + gs.rebounds + gs.assists + gs.steals + gs.blocks - gs.turnovers), 2) as efficiency_rating
FROM players p
JOIN game_stats gs ON p.player_id = gs.player_id
JOIN teams t ON p.team_id = t.team_id
GROUP BY p.player_id, p.first_name, p.last_name, t.team_name
ORDER BY efficiency_rating DESC
LIMIT 10;

-- 14. Find teams with winning records (more wins than losses)
WITH team_records AS (
    SELECT
        CASE
            WHEN home_score > away_score THEN home_team_id
            ELSE away_team_id
        END as winning_team,
        CASE
            WHEN home_score < away_score THEN home_team_id
            ELSE away_team_id
        END as losing_team
    FROM games
)
SELECT t.team_name,
       COUNT(CASE WHEN tr.winning_team = t.team_id THEN 1 END) as wins,
       COUNT(CASE WHEN tr.losing_team = t.team_id THEN 1 END) as losses
FROM teams t
LEFT JOIN team_records tr ON t.team_id = tr.winning_team OR t.team_id = tr.losing_team
GROUP BY t.team_id, t.team_name
HAVING COUNT(CASE WHEN tr.winning_team = t.team_id THEN 1 END) >
       COUNT(CASE WHEN tr.losing_team = t.team_id THEN 1 END)
ORDER BY wins DESC;

-- 15. Calculate field goal percentage for each player
SELECT p.first_name, p.last_name, t.team_name,
       SUM(gs.field_goals_made) as total_fgm,
       SUM(gs.field_goals_attempted) as total_fga,
       ROUND(
           CAST(SUM(gs.field_goals_made) AS FLOAT) /
           NULLIF(SUM(gs.field_goals_attempted), 0) * 100,
           2
       ) as fg_percentage
FROM players p
JOIN game_stats gs ON p.player_id = gs.player_id
JOIN teams t ON p.team_id = t.team_id
GROUP BY p.player_id, p.first_name, p.last_name, t.team_name
HAVING SUM(gs.field_goals_attempted) > 0
ORDER BY fg_percentage DESC;

-- 16. Triple-double finder (10+ points, rebounds, and assists in a game)
SELECT p.first_name || ' ' || p.last_name as player_name,
       t.team_name,
       g.game_date,
       gs.points,
       gs.rebounds,
       gs.assists
FROM game_stats gs
JOIN players p ON gs.player_id = p.player_id
JOIN teams t ON gs.team_id = t.team_id
JOIN games g ON gs.game_id = g.game_id
WHERE gs.points >= 10
  AND gs.rebounds >= 10
  AND gs.assists >= 10
ORDER BY g.game_date;

-- 17. Player comparison: Points vs Salary efficiency
SELECT p.first_name, p.last_name,
       p.salary,
       AVG(gs.points) as avg_points,
       ROUND(p.salary / NULLIF(AVG(gs.points), 0), 2) as dollars_per_point
FROM players p
JOIN game_stats gs ON p.player_id = gs.player_id
WHERE p.salary > 0
GROUP BY p.player_id, p.first_name, p.last_name, p.salary
ORDER BY dollars_per_point ASC
LIMIT 10;

-- 18. Find clutch players (high performance in close games)
WITH close_games AS (
    SELECT game_id
    FROM games
    WHERE ABS(home_score - away_score) <= 5
)
SELECT p.first_name, p.last_name,
       COUNT(gs.game_id) as close_games_played,
       ROUND(AVG(gs.points), 1) as avg_points_close_games,
       ROUND(AVG(gs.assists), 1) as avg_assists_close_games
FROM game_stats gs
JOIN players p ON gs.player_id = p.player_id
JOIN close_games cg ON gs.game_id = cg.game_id
GROUP BY p.player_id, p.first_name, p.last_name
ORDER BY avg_points_close_games DESC;

-- 19. Team offensive statistics
SELECT t.team_name,
       COUNT(DISTINCT gs.game_id) as games_played,
       ROUND(AVG(gs.points), 1) as avg_points_per_player,
       SUM(gs.points) as total_team_points,
       ROUND(AVG(gs.field_goals_made * 100.0 / NULLIF(gs.field_goals_attempted, 0)), 1) as team_fg_pct
FROM teams t
JOIN game_stats gs ON t.team_id = gs.team_id
GROUP BY t.team_id, t.team_name
ORDER BY total_team_points DESC;

-- 20. Find the best rebounders by position
WITH ranked_rebounders AS (
    SELECT p.first_name, p.last_name, p.position, t.team_name,
           AVG(gs.rebounds) as avg_rebounds,
           ROW_NUMBER() OVER (PARTITION BY p.position ORDER BY AVG(gs.rebounds) DESC) as rank
    FROM players p
    JOIN game_stats gs ON p.player_id = gs.player_id
    JOIN teams t ON p.team_id = t.team_id
    GROUP BY p.player_id, p.first_name, p.last_name, p.position, t.team_name
)
SELECT first_name, last_name, position, team_name, ROUND(avg_rebounds, 1) as avg_rebounds
FROM ranked_rebounders
WHERE rank = 1
ORDER BY avg_rebounds DESC;


-- ============================================
-- BUSINESS INTELLIGENCE / ANALYTICS QUERIES
-- ============================================

-- 21. Salary cap analysis by team
SELECT t.team_name,
       COUNT(p.player_id) as roster_size,
       ROUND(SUM(p.salary), 2) as total_payroll,
       ROUND(AVG(p.salary), 2) as avg_player_salary,
       ROUND(MAX(p.salary), 2) as highest_paid_player
FROM teams t
LEFT JOIN players p ON t.team_id = p.team_id
GROUP BY t.team_id, t.team_name
ORDER BY total_payroll DESC;

-- 22. Age distribution analysis
SELECT
    CASE
        WHEN (JULIANDAY('2024-01-01') - JULIANDAY(birth_date)) / 365.25 < 25 THEN 'Under 25'
        WHEN (JULIANDAY('2024-01-01') - JULIANDAY(birth_date)) / 365.25 BETWEEN 25 AND 29 THEN '25-29'
        WHEN (JULIANDAY('2024-01-01') - JULIANDAY(birth_date)) / 365.25 BETWEEN 30 AND 34 THEN '30-34'
        ELSE '35+'
    END as age_group,
    COUNT(*) as player_count,
    ROUND(AVG(salary), 2) as avg_salary
FROM players
WHERE birth_date IS NOT NULL
GROUP BY age_group
ORDER BY age_group;

-- 23. Home court advantage analysis
SELECT
    SUM(CASE WHEN home_score > away_score THEN 1 ELSE 0 END) as home_wins,
    SUM(CASE WHEN home_score < away_score THEN 1 ELSE 0 END) as home_losses,
    ROUND(
        CAST(SUM(CASE WHEN home_score > away_score THEN 1 ELSE 0 END) AS FLOAT) /
        COUNT(*) * 100,
        1
    ) as home_win_percentage
FROM games;

-- 24. Most balanced scorers (players with good points, rebounds, assists)
SELECT p.first_name, p.last_name, t.team_name,
       ROUND(AVG(gs.points), 1) as ppg,
       ROUND(AVG(gs.rebounds), 1) as rpg,
       ROUND(AVG(gs.assists), 1) as apg,
       ROUND(AVG(gs.points + gs.rebounds + gs.assists), 1) as total_contribution
FROM players p
JOIN game_stats gs ON p.player_id = gs.player_id
JOIN teams t ON p.team_id = t.team_id
GROUP BY p.player_id, p.first_name, p.last_name, t.team_name
HAVING AVG(gs.points) > 15
   AND AVG(gs.rebounds) > 5
   AND AVG(gs.assists) > 5
ORDER BY total_contribution DESC;

-- 25. Draft class analysis
SELECT draft_year,
       COUNT(*) as players_in_database,
       ROUND(AVG(salary), 2) as avg_salary,
       ROUND(AVG(gs.points), 1) as avg_points
FROM players p
LEFT JOIN game_stats gs ON p.player_id = gs.player_id
WHERE draft_year IS NOT NULL
GROUP BY draft_year
ORDER BY draft_year DESC;

-- 26. Defensive specialists (high steals and blocks, moderate scoring)
SELECT p.first_name, p.last_name, t.team_name,
       ROUND(AVG(gs.steals), 1) as avg_steals,
       ROUND(AVG(gs.blocks), 1) as avg_blocks,
       ROUND(AVG(gs.steals + gs.blocks), 1) as defensive_impact,
       ROUND(AVG(gs.points), 1) as avg_points
FROM players p
JOIN game_stats gs ON p.player_id = gs.player_id
JOIN teams t ON p.team_id = t.team_id
GROUP BY p.player_id, p.first_name, p.last_name, t.team_name
HAVING AVG(gs.steals + gs.blocks) >= 2
ORDER BY defensive_impact DESC;

-- 27. Consistency analysis (standard deviation of points scored)
-- Players with low variance are more consistent
SELECT p.first_name, p.last_name,
       ROUND(AVG(gs.points), 1) as avg_points,
       COUNT(gs.game_id) as games_played,
       ROUND(
           SQRT(
               AVG(gs.points * gs.points) - (AVG(gs.points) * AVG(gs.points))
           ),
           2
       ) as points_std_dev
FROM players p
JOIN game_stats gs ON p.player_id = gs.player_id
GROUP BY p.player_id, p.first_name, p.last_name
HAVING COUNT(gs.game_id) >= 2
ORDER BY avg_points DESC;

-- 28. Conference strength comparison
SELECT t.conference,
       COUNT(DISTINCT t.team_id) as teams,
       ROUND(AVG(gs.points), 1) as avg_points_per_game,
       SUM(t.championships) as total_championships
FROM teams t
JOIN game_stats gs ON t.team_id = gs.team_id
GROUP BY t.conference;

-- 29. Find players who excel in multiple categories (20+ points, 5+ assists)
SELECT p.first_name || ' ' || p.last_name as player_name,
       t.team_name,
       COUNT(gs.game_id) as qualifying_games,
       ROUND(AVG(gs.points), 1) as avg_points,
       ROUND(AVG(gs.assists), 1) as avg_assists
FROM players p
JOIN game_stats gs ON p.player_id = gs.player_id
JOIN teams t ON p.team_id = t.team_id
WHERE gs.points >= 20 AND gs.assists >= 5
GROUP BY p.player_id, player_name, t.team_name
ORDER BY qualifying_games DESC, avg_points DESC;

-- 30. Historical team success vs current roster investment
SELECT t.team_name,
       t.championships,
       t.founded_year,
       COUNT(p.player_id) as current_roster_size,
       ROUND(SUM(p.salary), 2) as total_payroll,
       ROUND(SUM(p.salary) / NULLIF(t.championships, 0), 2) as payroll_per_championship
FROM teams t
LEFT JOIN players p ON t.team_id = p.team_id
GROUP BY t.team_id, t.team_name, t.championships, t.founded_year
ORDER BY t.championships DESC, total_payroll DESC;