package model;

import java.sql.ResultSet;
import java.sql.SQLException;

public class Brand {
    private int id;
    private String name;
    private boolean status;

    public Brand() {
    }

    public Brand(int id, String name, boolean status) {
        this.id = id;
        this.name = name;
        this.status = status;
    }

    public Brand(ResultSet rs) throws SQLException {
        this.id = rs.getInt("id");
        this.name = rs.getString("name");
        this.status = rs.getBoolean("status");
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public boolean isStatus() { return status; }
    public void setStatus(boolean status) { this.status = status; }
}