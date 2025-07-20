-- SQL III Conditional Logic, Subqueries, CTEs and Window Functions
-- Queries - Solutions to exercises from the intro-to-sql-III-subqueries.md file.


-- Part 1: Complex Conditions with CASE

-- Exercise 1.1
-- Create a query that categorizes games based on attendance and shows the count of games in each category from the `mbb_games_sr` table.
SELECT 
    CASE 
        WHEN attendance >= 15000 THEN 'High Attendance'
        WHEN attendance >= 5000 THEN 'Medium Attendance'
        WHEN attendance > 0 THEN 'Low Attendance'
        ELSE 'No Data'
    END AS attendance_category,
    COUNT(*) as game_count
FROM bigquery-public-data.ncaa_basketball.mbb_games_sr
GROUP BY attendance_category


-- Part 2: Subqueries

-- Exercise 2.1
-- Which games had above-average attendance for their season? Use the `mbb_games_sr` table.  
-- **Hint:** you will need to use a subquery in the `WHERE` clause.
SELECT 
    season,
    scheduled_date,
    h_name AS home_team,
    attendance
FROM bigquery-public-data.ncaa_basketball.mbb_games_sr g1
WHERE attendance > (
    SELECT AVG(attendance)
    FROM bigquery-public-data.ncaa_basketball.mbb_games_sr g2
    WHERE g2.season = g1.season
)
ORDER BY attendance DESC;


-- Part 3: Common Table Expressions (CTEs)

-- Exercise 3.1
-- Use a CTE to find the average attendance for each team from the `mbb_games_sr`.
WITH team_attendance AS (
    SELECT 
        h_name AS team_name,
        AVG(attendance) AS avg_attendance
    FROM `bigquery-public-data.ncaa_basketball.mbb_games_sr`
    GROUP BY team_name
)
SELECT * FROM team_attendance;


-- Stretch Exercise 3.1
-- Use a CTE to find teams that have both above-average venue capacity and above-average game attendance from the `mbb_teams` and `mbb_games_sr` tables.
WITH avg_metrics AS (
    SELECT 
        AVG(t.venue_capacity) as avg_capacity,
        AVG(g.attendance) as avg_attendance
    FROM bigquery-public-data.ncaa_basketball.mbb_teams t
    JOIN bigquery-public-data.ncaa_basketball.mbb_games_sr g
    ON t.name = g.h_name
),
team_metrics AS (
    SELECT 
        t.name,
        t.venue_capacity,
        AVG(g.attendance) as avg_attendance
    FROM bigquery-public-data.ncaa_basketball.mbb_teams t
    JOIN bigquery-public-data.ncaa_basketball.mbb_games_sr g
    ON t.name = g.h_name
    GROUP BY t.name, t.venue_capacity
)
SELECT 
    tm.name,
    tm.venue_capacity,
    tm.avg_attendance
FROM team_metrics tm, avg_metrics am
WHERE tm.venue_capacity > am.avg_capacity
    AND tm.avg_attendance > am.avg_attendance
ORDER BY tm.avg_attendance DESC;


-- Part 4: Window Functions

-- Exercise 4.1
-- Create a query that shows each team's average attendance and their ranking within their conference.
SELECT 
    conf_name,
    h_name AS team_name,
    AVG(attendance) AS avg_attendance,
    RANK() OVER (
        PARTITION BY conf_name 
        ORDER BY AVG(attendance) DESC
    ) as attendance_rank_in_conf
FROM bigquery-public-data.ncaa_basketball.mbb_games_sr g
JOIN bigquery-public-data.ncaa_basketball.mbb_teams t
ON g.h_name = t.name
GROUP BY conf_name, team_name
ORDER BY conf_name, avg_attendance DESC;
