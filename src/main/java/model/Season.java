package model;
public class Season {
    private int seasonId;
    private int year;
    private String startDate;
    private String endDate;
    private String winner;
    public Season() {}
    public Season(int seasonId, int year, String startDate, String endDate, String winner) {
        this.seasonId = seasonId; this.year = year; this.startDate = startDate;
        this.endDate = endDate; this.winner = winner;
    }
    public int getSeasonId() { return seasonId; }
    public void setSeasonId(int seasonId) { this.seasonId = seasonId; }
    public int getYear() { return year; }
    public void setYear(int year) { this.year = year; }
    public String getStartDate() { return startDate; }
    public void setStartDate(String startDate) { this.startDate = startDate; }
    public String getEndDate() { return endDate; }
    public void setEndDate(String endDate) { this.endDate = endDate; }
    public String getWinner() { return winner; }
    public void setWinner(String winner) { this.winner = winner; }
}
