# UPPL T20 — Enterprise Relational Database & Analytics Engine (MS SQL Server)

## 📌 Project Overview
This project takes raw ball-by-ball T20 cricket data and transforms it into a normalized enterprise relational database on **Microsoft SQL Server**. The flat dataset was normalized into 5 related tables and analyzed using 15+ T-SQL queries — including joins, aggregations, window functions, and CTEs — to extract meaningful cricket insights.

The same cleaned dataset has been used consistently across my Excel, Power BI, and SQL portfolio projects, demonstrating an end-to-end analytics workflow from raw data to visualization to relational database analysis.

## 🗂️ Database Schema
The flat dataset was normalized into 5 tables to remove redundancy and establish proper relationships:

- **teams** — unique team names
- **venues** — unique venue/city combinations
- **players** — unique player names (batters, bowlers, dismissed players)
- **matches** — match-level details, linked to teams and venues
- **deliveries** — ball-by-ball fact table, linked to matches, teams, and players

![ERD Diagram](screenshots/erd_diagram.png)

## 🛠️ Tools Used
- **Microsoft SQL Server** — schema design and analytical queries (T-SQL)
- **SSMS (SQL Server Management Studio)** — database management and ERD generation
- **Python (pandas)** — data cleaning and normalization

## 📁 Repository Structure
```
UPPL-T20-Enterprise-Relational-Database-Analytics-Engine-MS-SQL-Server/
├── Data/              # Normalized CSV files
├── sql/
│   ├── schema.sql     # Database and table creation scripts
│   └── queries.sql    # Analytical T-SQL queries
├── scripts/
│   └── clean_data.py  # Python script to normalize raw Excel data
├── screenshots/       # Query output screenshots and ERD diagram
└── README.md
```

## 🔍 Key Insights & Sample Queries

### 1. Top 10 Run Scorers of the Tournament
```sql
SELECT TOP 10 p.player_name, SUM(d.runs_scored) AS total_runs
FROM deliveries d
JOIN players p ON d.batter_id = p.player_id
GROUP BY p.player_name
ORDER BY total_runs DESC;
```
![Top Run Scorers](screenshots/top_run_scorers.png)

### 2. Top 10 Wicket Takers
```sql
SELECT TOP 10 p.player_name, COUNT(*) AS wickets
FROM deliveries d
JOIN players p ON d.bowler_id = p.player_id
WHERE d.wicket_type IS NOT NULL AND d.wicket_type NOT IN ('run out')
GROUP BY p.player_name
ORDER BY wickets DESC;
```
![Top Wicket Takers](screenshots/top_wicket_takers.png)

### 3. Match-wise Top Scorer (CTE + Window Function)
```sql
WITH match_batter_runs AS (
    SELECT d.match_id, p.player_name, SUM(d.runs_scored) AS runs,
           ROW_NUMBER() OVER (PARTITION BY d.match_id ORDER BY SUM(d.runs_scored) DESC) AS rn
    FROM deliveries d
    JOIN players p ON d.batter_id = p.player_id
    GROUP BY d.match_id, p.player_name
)
SELECT match_id, player_name, runs
FROM match_batter_runs
WHERE rn = 1
ORDER BY match_id;
```
![Match Top Scorers](screenshots/match_top_scorers.png)

### 4. Toss Impact on Match Result
```sql
SELECT
    COUNT(*) AS total_matches,
    SUM(CASE WHEN toss_winner_id = winner_id THEN 1 ELSE 0 END) AS toss_and_match_won
FROM matches
WHERE winner_id IS NOT NULL;
```
![Toss Impact](screenshots/toss_impact.png)

### 5. Team-wise Total Wins
```sql
SELECT t.team_name, COUNT(*) AS total_wins
FROM matches m
JOIN teams t ON m.winner_id = t.team_id
GROUP BY t.team_name
ORDER BY total_wins DESC;
```
![Team Wise Wins](screenshots/team_wise_wins.png)

## 📊 Related Projects
- Excel Dashboard — built on the same cleaned dataset
- Power BI Dashboard — built on the same cleaned dataset

## 👤 Author
**Madhur Bist**
Aspiring Data Analyst | Learning SQL, Excel, Power BI, and AI Automation
