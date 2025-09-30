# 🏀 NBA SQL Database Project

![SQL](https://img.shields.io/badge/SQL-Database-blue.svg)
![SQLite](https://img.shields.io/badge/SQLite-3.0+-green.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

As an NBA enthusiast, I created this SQL database project to practice and demonstrate database design and querying skills. This project features a relational database with NBA teams, players, games, and statistics, along with 30 progressively complex SQL queries.

## 📊 Project Overview

This database contains:
- **10 NBA teams** with conference and historical data
- **30+ players** with detailed stats and salaries
- **10 games** from the 2023-24 season
- **40+ individual game performances** with comprehensive statistics

## 🗂️ Database Schema

### Tables

**teams**
- `team_id` (PK) - Unique identifier
- `team_name` - Team name
- `city` - City location
- `conference` - East or West
- `division` - Division name
- `founded_year` - Year established
- `championships` - Number of championships won

**players**
- `player_id` (PK) - Unique identifier
- `first_name`, `last_name` - Player names
- `team_id` (FK) - References teams
- `position` - PG, SG, SF, PF, C
- `height_inches` - Height in inches
- `weight_lbs` - Weight in pounds
- `birth_date` - Date of birth
- `jersey_number` - Jersey number
- `draft_year` - Year drafted
- `salary` - Annual salary

**games**
- `game_id` (PK) - Unique identifier
- `game_date` - Date of game
- `home_team_id` (FK) - Home team
- `away_team_id` (FK) - Away team
- `home_score` - Home team score
- `away_score` - Away team score
- `season` - Season identifier
- `playoff_game` - Boolean flag

**game_stats**
- `stat_id` (PK) - Unique identifier
- `game_id` (FK) - References games
- `player_id` (FK) - References players
- `team_id` (FK) - References teams
- Statistics: points, rebounds, assists, steals, blocks, turnovers
- Shooting: FGM/FGA, 3PM/3PA, FTM/FTA

### Entity Relationship Diagram
```
teams (1) ─── (N) players
teams (1) ─── (N) games (home_team)
teams (1) ─── (N) games (away_team)
players (1) ─── (N) game_stats
games (1) ─── (N) game_stats
```

## 🚀 Getting Started

### Prerequisites
- SQLite3 (comes pre-installed on most systems)
- OR any SQL database client (MySQL, PostgreSQL, etc. with minor syntax adjustments)

### Setup Instructions

1. **Clone the repository**
```bash
git clone https://github.com/Jyyoungg/nba-sql-database.git
cd nba-sql-database
```

2. **Create and populate the database**
```bash
# Using SQLite command line
sqlite3 nba.db < schema.sql
sqlite3 nba.db < sample_data.sql
```

3. **Run queries**
```bash
# Interactive mode
sqlite3 nba.db

# Run a specific query
sqlite3 nba.db < queries.sql
```

### Alternative: GUI Tools
You can also use:
- **DB Browser for SQLite** (free, cross-platform)
- **DBeaver** (universal database tool)
- **DataGrip** (JetBrains)

## 📝 Query Categories

The `queries.sql` file contains **30 SQL queries** organized by difficulty:

### Basic Queries (1-5)
- Simple SELECT statements
- WHERE clauses and filtering
- ORDER BY and basic sorting
- Date range queries

**Example:**
```sql
-- Find all players making over $40 million
SELECT first_name, last_name, salary
FROM players
WHERE salary > 40000000
ORDER BY salary DESC;
```

### Intermediate Queries (6-10)
- JOINs across multiple tables
- GROUP BY and aggregations
- COUNT, AVG, SUM, MIN, MAX
- HAVING clauses

**Example:**
```sql
-- Average salary by position
SELECT position,
       COUNT(*) as player_count,
       ROUND(AVG(salary), 2) as avg_salary
FROM players
GROUP BY position
ORDER BY avg_salary DESC;
```

### Advanced Queries (11-20)
- Subqueries and CTEs (Common Table Expressions)
- Window functions (ROW_NUMBER, PARTITION BY)
- Complex JOINs
- Calculated fields and metrics
- Efficiency ratings and performance metrics

**Example:**
```sql
-- Find triple-doubles (10+ points, rebounds, assists)
SELECT p.first_name || ' ' || p.last_name as player_name,
       g.game_date,
       gs.points, gs.rebounds, gs.assists
FROM game_stats gs
JOIN players p ON gs.player_id = p.player_id
JOIN games g ON gs.game_id = g.game_id
WHERE gs.points >= 10
  AND gs.rebounds >= 10
  AND gs.assists >= 10;
```

### Analytics Queries (21-30)
- Business intelligence insights
- Salary cap analysis
- Performance trends
- Statistical analysis (standard deviation)
- Multi-table aggregations

**Example:**
```sql
-- Salary cap analysis by team
SELECT t.team_name,
       COUNT(p.player_id) as roster_size,
       ROUND(SUM(p.salary), 2) as total_payroll,
       ROUND(AVG(p.salary), 2) as avg_player_salary
FROM teams t
LEFT JOIN players p ON t.team_id = p.team_id
GROUP BY t.team_name
ORDER BY total_payroll DESC;
```

## 🎯 Key SQL Concepts Demonstrated

- ✅ **Database Design** - Normalized schema with proper relationships
- ✅ **Data Types** - VARCHAR, INTEGER, DATE, DECIMAL, BOOLEAN
- ✅ **Primary & Foreign Keys** - Referential integrity
- ✅ **Indexes** - Performance optimization
- ✅ **CRUD Operations** - Create, Read, Update, Delete
- ✅ **JOINs** - INNER, LEFT, multiple table joins
- ✅ **Aggregations** - GROUP BY, HAVING, COUNT, SUM, AVG
- ✅ **Subqueries** - Nested SELECT statements
- ✅ **CTEs** - Common Table Expressions (WITH clause)
- ✅ **Window Functions** - ROW_NUMBER, PARTITION BY
- ✅ **Calculated Fields** - Mathematical operations
- ✅ **String Functions** - Concatenation (||)
- ✅ **Date Functions** - JULIANDAY for age calculations
- ✅ **Conditional Logic** - CASE statements
- ✅ **NULL handling** - NULLIF, IS NULL
- ✅ **Type Casting** - CAST for data type conversion

## 📈 Sample Analysis Results

### Top 5 Highest Paid Players
| Player | Team | Salary |
|--------|------|--------|
| Stephen Curry | Warriors | $51,915,615 |
| Joel Embiid | Sixers | $51,281,323 |
| Nikola Jokic | Nuggets | $51,415,938 |
| Bradley Beal | Suns | $50,203,930 |
| Damian Lillard | Bucks | $48,788,888 |

### Average Points Per Game Leaders
| Player | Team | PPG | RPG | APG |
|--------|------|-----|-----|-----|
| Giannis Antetokounmpo | Bucks | 38.0 | 13.0 | 7.0 |
| Luka Doncic | Mavericks | 30.0 | 7.0 | 8.5 |
| Jayson Tatum | Celtics | 33.5 | 8.5 | 4.5 |

## 🎓 What I Learned

Building this project helped me develop:
- **Database Design** - Creating normalized schemas and relationships
- **SQL Proficiency** - Writing queries from basic to advanced
- **Data Modeling** - Understanding entity relationships
- **Performance Optimization** - Using indexes effectively
- **Analytical Thinking** - Extracting insights from data
- **Real-world Application** - Applying SQL to sports analytics

## 🔮 Future Enhancements

- [ ] Add more seasons of historical data
- [ ] Create views for commonly used queries
- [ ] Implement stored procedures for complex calculations
- [ ] Add triggers for data validation
- [ ] Expand to include more advanced stats (PER, Win Shares, etc.)
- [ ] Create Python scripts to analyze and visualize query results
- [ ] Add playoff bracket/series tracking

## 💡 Use Cases

This database can be used to answer questions like:
- Which teams have the highest payrolls?
- Who are the most efficient scorers?
- Which players perform best in close games?
- What is the average age by position?
- How does home court advantage affect win rates?
- Which players are most consistent?

## 🛠️ Technologies Used

- **SQLite** - Lightweight, file-based database
- **SQL** - Structured Query Language
- **Git** - Version control

## 📚 Learning Resources

If you want to learn SQL, I recommend:
- [SQLite Tutorial](https://www.sqlitetutorial.net/)
- [Mode Analytics SQL Tutorial](https://mode.com/sql-tutorial/)
- [LeetCode SQL Problems](https://leetcode.com/problemset/database/)
- [HackerRank SQL](https://www.hackerrank.com/domains/sql)

## 🤝 Contributing

Feel free to fork this project and add:
- More teams and players
- Additional seasons
- New query examples
- Performance optimizations

## 📄 License

This project is licensed under the MIT License.

## 👤 Author

**Jyyoungg**
- GitHub: [@Jyyoungg](https://github.com/Jyyoungg)

## 🙏 Acknowledgments

- NBA statistics and data structure inspired by real NBA databases
- Built to demonstrate SQL skills and sports analytics passion

---

⭐ If you find this project helpful, please consider giving it a star!