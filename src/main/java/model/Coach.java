package model;
public class Coach {
    private int coachId;
    private String coachName;
    private int experience;
    public Coach() {}
    public Coach(int coachId, String coachName, int experience) {
        this.coachId = coachId; this.coachName = coachName; this.experience = experience;
    }
    public int getCoachId() { return coachId; }
    public void setCoachId(int coachId) { this.coachId = coachId; }
    public String getCoachName() { return coachName; }
    public void setCoachName(String coachName) { this.coachName = coachName; }
    public int getExperience() { return experience; }
    public void setExperience(int experience) { this.experience = experience; }
}
