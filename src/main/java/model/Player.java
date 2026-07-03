package model;
public class Player {
    private int playerId;
    private String playerName;
    private String position;
    private double height;
    private double weight;
    private String teamName;
    public Player() {}
    public Player(int playerId, String playerName, String position, double height, double weight) {
        this.playerId = playerId; this.playerName = playerName; this.position = position;
        this.height = height; this.weight = weight;
    }
    public int getPlayerId() { return playerId; }
    public void setPlayerId(int playerId) { this.playerId = playerId; }
    public String getPlayerName() { return playerName; }
    public void setPlayerName(String playerName) { this.playerName = playerName; }
    public String getPosition() { return position; }
    public void setPosition(String position) { this.position = position; }
    public double getHeight() { return height; }
    public void setHeight(double height) { this.height = height; }
    public double getWeight() { return weight; }
    public void setWeight(double weight) { this.weight = weight; }
    public String getTeamName() { return teamName; }
    public void setTeamName(String teamName) { this.teamName = teamName; }
}
