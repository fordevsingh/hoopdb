package main;

import com.google.gson.Gson;
import dao.*;
import io.javalin.Javalin;
import io.javalin.http.staticfiles.Location;
import model.*;

import java.util.Map;

public class Main {

    static final Gson gson = new Gson();
    static final PlayerDAO playerDAO = new PlayerDAO();
    static final TeamDAO teamDAO = new TeamDAO();
    static final CoachDAO coachDAO = new CoachDAO();
    static final MatchDAO matchDAO = new MatchDAO();
    static final PerformanceDAO performanceDAO = new PerformanceDAO();
    static final ReportsDAO reportsDAO = new ReportsDAO();

    public static void main(String[] args) {

        Javalin app = Javalin.create(config -> {
            config.staticFiles.add("/public", Location.CLASSPATH);
        }).start(7070);

        app.before(ctx -> {
            ctx.header("Access-Control-Allow-Origin", "*");
            ctx.header("Content-Type", "application/json");
        });

        app.get("/api/dashboard", ctx -> {
            try {
                ctx.result(gson.toJson(reportsDAO.getDashboardStats()));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/players", ctx -> {
            try {
                String q = ctx.queryParam("search");
                if (q != null && !q.isBlank()) {
                    ctx.result(gson.toJson(playerDAO.search(q)));
                } else {
                    ctx.result(gson.toJson(playerDAO.getAllPlayers()));
                }
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.post("/api/players", ctx -> {
            try {
                Player p = gson.fromJson(ctx.body(), Player.class);
                int newId = playerDAO.addPlayer(p);
                ctx.status(201).result(gson.toJson(Map.of("playerId", newId, "message", "Player added")));
            } catch (Exception e) {
                ctx.status(400).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.delete("/api/players/{id}", ctx -> {
            try {
                playerDAO.deletePlayer(Integer.parseInt(ctx.pathParam("id")));
                ctx.result(gson.toJson(Map.of("message", "Player deleted")));
            } catch (Exception e) {
                ctx.status(400).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/teams", ctx -> {
            try {
                ctx.result(gson.toJson(teamDAO.getAllTeams()));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.post("/api/teams", ctx -> {
            try {
                Team t = gson.fromJson(ctx.body(), Team.class);
                int newId = teamDAO.addTeam(t);
                ctx.status(201).result(gson.toJson(Map.of("teamId", newId, "message", "Team added")));
            } catch (Exception e) {
                ctx.status(400).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/coaches", ctx -> {
            try {
                ctx.result(gson.toJson(coachDAO.getAllCoaches()));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.post("/api/coaches", ctx -> {
            try {
                Coach c = gson.fromJson(ctx.body(), Coach.class);
                int newId = coachDAO.addCoach(c);
                ctx.status(201).result(gson.toJson(Map.of("coachId", newId, "message", "Coach added")));
            } catch (Exception e) {
                ctx.status(400).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.put("/api/coaches/{id}", ctx -> {
            try {
                Coach c = gson.fromJson(ctx.body(), Coach.class);
                c.setCoachId(Integer.parseInt(ctx.pathParam("id")));
                boolean ok = coachDAO.updateCoach(c);
                ctx.result(gson.toJson(Map.of("message", ok ? "Updated" : "Not found")));
            } catch (Exception e) {
                ctx.status(400).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.delete("/api/coaches/{id}", ctx -> {
            try {
                coachDAO.deleteCoach(Integer.parseInt(ctx.pathParam("id")));
                ctx.result(gson.toJson(Map.of("message", "Coach deleted")));
            } catch (Exception e) {
                ctx.status(400).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/matches", ctx -> {
            try {
                ctx.result(gson.toJson(matchDAO.getAllMatches()));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.post("/api/matches", ctx -> {
            try {
                Match m = gson.fromJson(ctx.body(), Match.class);
                int newId = matchDAO.addMatch(m);
                ctx.status(201).result(gson.toJson(Map.of("matchId", newId, "message", "Match added")));
            } catch (Exception e) {
                ctx.status(400).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/matches/{id}/boxscore", ctx -> {
            try {
                ctx.result(gson.toJson(matchDAO.getBoxScore(Integer.parseInt(ctx.pathParam("id")))));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/venues", ctx -> {
            try {
                ctx.result(gson.toJson(matchDAO.getAllVenues()));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.post("/api/performance", ctx -> {
            try {
                Performance p = gson.fromJson(ctx.body(), Performance.class);
                performanceDAO.addOrUpdate(p);
                ctx.status(201).result(gson.toJson(Map.of("message", "Performance recorded")));
            } catch (Exception e) {
                ctx.status(400).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/performance/top", ctx -> {
            try {
                int n = Integer.parseInt(ctx.queryParamAsClass("n", String.class).getOrDefault("10"));
                ctx.result(gson.toJson(performanceDAO.getTopScorers(n)));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/reports/team-wins", ctx -> {
            try {
                ctx.result(gson.toJson(reportsDAO.getAllTimeTeamWins()));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/reports/career-avgs", ctx -> {
            try {
                ctx.result(gson.toJson(reportsDAO.getCareerAverages()));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/reports/standings/{seasonId}", ctx -> {
            try {
                ctx.result(gson.toJson(reportsDAO.getSeasonStandings(Integer.parseInt(ctx.pathParam("seasonId")))));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        app.get("/api/seasons", ctx -> {
            try {
                ctx.result(gson.toJson(reportsDAO.getSeasons()));
            } catch (Exception e) {
                ctx.status(500).result(gson.toJson(Map.of("error", e.getMessage())));
            }
        });

        System.out.println("🏀  HoopDB running → http://localhost:7070");

        Runtime.getRuntime().addShutdownHook(new Thread(util.DBConnection::closeConnection));
    }
}
