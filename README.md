# HoopDB

HoopDB is a basketball league management project I built for working with a relational database from a Java web app. It uses an Oracle database for the main data storage, a Java/Javalin backend for the API, and a simple HTML/CSS/JavaScript frontend for browsing and updating league data.

The idea was to make something more interesting than a basic CRUD demo, so the database has players, teams, coaches, seasons, venues, games, and player performances. The app also includes some reporting screens like standings, top teams, box scores, and career averages.

## Features

- Dashboard with totals for players, teams, matches, venues, coaches, and latest champion
- Player list with search, add, and delete
- Team and coach management
- Match records and box score lookup
- Player performance entry
- Reports for all-time team wins, career averages, and season standings
- Oracle SQL scripts for schema setup, sample data, procedures, sequences, and triggers

## Tech Stack

- Java 17
- Maven
- Javalin
- Oracle Database
- Oracle JDBC
- Gson
- HTML, CSS, and vanilla JavaScript

## Project Structure

```text
hoopdb/
├── pom.xml
├── sql/
│   ├── setup_large.sql
│   ├── procedures_triggers.sql
│   └── fix_database.sql
├── src/main/java/
│   ├── dao/
│   ├── model/
│   ├── util/
│   └── main/Main.java
└── src/main/resources/public/
    ├── index.html
    ├── style.css
    └── app.js
```

## Database Setup

This project expects Oracle to be running locally. In my setup, the connection is:

```text
jdbc:oracle:thin:@//localhost:1521/orclpdb1
username: system
password: mypassword1
```

If your Oracle setup is different, update the values in:

```text
src/main/java/util/DBConnection.java
```

Then run the SQL scripts in this order:

```sql
@sql/setup_large.sql
@sql/procedures_triggers.sql
```

`setup_large.sql` creates the main tables and inserts the sample league data.  
`procedures_triggers.sql` adds sequences, stored procedures, and triggers.

## Running the App

Build the project:

```bash
mvn clean package
```

Run it:

```bash
java -jar target/BasketballDB-1.0-SNAPSHOT.jar
```

Then open:

```text
http://localhost:7070
```

The frontend is served by Javalin, so there is no separate frontend server to start.

## API Routes

Some of the main routes are:

```text
GET    /api/dashboard
GET    /api/players
POST   /api/players
DELETE /api/players/{id}
GET    /api/teams
POST   /api/teams
GET    /api/coaches
POST   /api/coaches
PUT    /api/coaches/{id}
DELETE /api/coaches/{id}
GET    /api/matches
POST   /api/matches
GET    /api/matches/{id}/boxscore
POST   /api/performance
GET    /api/reports/team-wins
GET    /api/reports/career-avgs
GET    /api/reports/standings/{seasonId}
```

## Notes

- This was mainly made as a database/web app project, so the focus is on connecting the Java backend to Oracle and using SQL features properly.
- The database credentials are currently hardcoded for local development. In a real deployment, I would move those into environment variables.
- The UI is intentionally simple and uses plain JavaScript instead of a frontend framework.
- The sample data is basketball/NBA-inspired and is meant for testing the database and reports.

## What I Learned

This project helped me practice designing related tables, writing joins and reports, using JDBC from Java, organizing DAO classes, and connecting a backend API to a browser UI. I also got more comfortable with triggers/procedures in Oracle and with building a full project instead of just isolated SQL queries.
