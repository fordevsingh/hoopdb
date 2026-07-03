package model;
public class Team {
    private int teamId;
    private String teamName;
    private String city;
    private int coachId;
    private String startDate;
    public Team() {}
    public Team(int teamId, String teamName, String city, int coachId, String startDate) {
        this.teamId = teamId; this.teamName = teamName; this.city = city;
        this.coachId = coachId; this.startDate = startDate;
    }
    public int getTeamId() { return teamId; }
    public void setTeamId(int teamId) { this.teamId = teamId; }
    public String getTeamName() { return teamName; }
    public void setTeamName(String teamName) { this.teamName = teamName; }
    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }
    public int getCoachId() { return coachId; }
    public void setCoachId(int coachId) { this.coachId = coachId; }
    public String getStartDate() { return startDate; }
    public void setStartDate(String startDate) { this.startDate = startDate; }
}
