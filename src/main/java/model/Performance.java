package model;
public class Performance {
    private int playerId;
    private int matchId;
    private int points;
    private int assists;
    private int rebounds;
    private int minutes;
    public Performance() {}
    public Performance(int playerId, int matchId, int points, int assists, int rebounds, int minutes) {
        this.playerId = playerId; this.matchId = matchId; this.points = points;
        this.assists = assists; this.rebounds = rebounds; this.minutes = minutes;
    }
    public int getPlayerId() { return playerId; }
    public void setPlayerId(int p) { this.playerId = p; }
    public int getMatchId() { return matchId; }
    public void setMatchId(int m) { this.matchId = m; }
    public int getPoints() { return points; }
    public void setPoints(int p) { this.points = p; }
    public int getAssists() { return assists; }
    public void setAssists(int a) { this.assists = a; }
    public int getRebounds() { return rebounds; }
    public void setRebounds(int r) { this.rebounds = r; }
    public int getMinutes() { return minutes; }
    public void setMinutes(int m) { this.minutes = m; }
}
