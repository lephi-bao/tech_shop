package model;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;

public class Order {
    private int id;
    private int id_user;
    private String receiver_name;
    private String phone;
    private String address;
    private String note;
    private BigDecimal total;
    private String payment_method;
    private String payment_status;
    private String status;
    private Timestamp created_at;
    private Timestamp updated_at;
    private List<OrderDetail> details;

    public Order() {
    }

    public Order(ResultSet rs) throws SQLException {
        this.id = rs.getInt("id");
        this.id_user = rs.getInt("id_user");
        this.receiver_name = rs.getString("receiver_name");
        this.phone = rs.getString("phone");
        this.address = rs.getString("address");
        this.note = rs.getString("note");
        this.total = rs.getBigDecimal("total");
        this.payment_method = rs.getString("payment_method");
        this.payment_status = rs.getString("payment_status");
        this.status = rs.getString("status");
        this.created_at = rs.getTimestamp("created_at");
        this.updated_at = rs.getTimestamp("updated_at");
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getId_user() { return id_user; }
    public void setId_user(int id_user) { this.id_user = id_user; }

    public String getReceiver_name() { return receiver_name; }
    public void setReceiver_name(String receiver_name) { this.receiver_name = receiver_name; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }

    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }

    public String getPayment_method() { return payment_method; }
    public void setPayment_method(String payment_method) { this.payment_method = payment_method; }

    public String getPayment_status() { return payment_status; }
    public void setPayment_status(String payment_status) { this.payment_status = payment_status; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Timestamp getCreated_at() { return created_at; }
    public void setCreated_at(Timestamp created_at) { this.created_at = created_at; }

    public Timestamp getUpdated_at() { return updated_at; }
    public void setUpdated_at(Timestamp updated_at) { this.updated_at = updated_at; }

    public List<OrderDetail> getDetails() { return details; }
    public void setDetails(List<OrderDetail> details) { this.details = details; }
}