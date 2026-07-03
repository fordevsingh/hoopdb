package model;
public class Match {
    private int matchId;
    private int venueId;
    private String venueName;
    private String matchDate;
    private String winner;
    public Match() {}
    public Match(int matchId, int venueId, String venueName, String matchDate, String winner) {
        this.matchId = matchId; this.venueId = venueId; this.venueName = venueName;
        this.matchDate = matchDate; this.winner = winner;
    }
    public int getMatchId() { return matchId; }
    public void setMatchId(int matchId) { this.matchId = matchId; }
    public int getVenueId() { return venueId; }
    public void setVenueId(int venueId) { this.venueId = venueId; }
    public String getVenueName() { return venueName; }
    public void setVenueName(String venueName) { this.venueName = venueName; }
    public String getMatchDate() { return matchDate; }
    public void setMatchDate(String matchDate) { this.matchDate = matchDate; }
    public String getWinner() { return winner; }
    public void setWinner(String winner) { this.winner = winner; }
}
