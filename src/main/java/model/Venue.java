package model;
public class Venue {
    private int venueId;
    private String venueName;
    private String city;
    public Venue() {}
    public Venue(int venueId, String venueName, String city) {
        this.venueId = venueId; this.venueName = venueName; this.city = city;
    }
    public int getVenueId() { return venueId; }
    public void setVenueId(int venueId) { this.venueId = venueId; }
    public String getVenueName() { return venueName; }
    public void setVenueName(String venueName) { this.venueName = venueName; }
    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }
}
