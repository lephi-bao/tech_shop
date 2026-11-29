package data.impl;

import data.dao.UserDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.User;

public class UserImpl implements UserDao {

    @Override
    public User findByEmailOrPhone(String loginId) {
        String sql = "SELECT * FROM users WHERE email = ? OR phone = ? LIMIT 1";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return null;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, loginId);
                ps.setString(2, loginId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return new User(rs);
                    }
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(UserImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return null;
    }

    @Override
    public boolean existsByEmailOrPhone(String email, String phone) {
        String sql = "SELECT id FROM users WHERE email = ? OR phone = ? LIMIT 1";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, email);
                ps.setString(2, phone);
                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next();
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(UserImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return false;
    }

    @Override
    public boolean insert(User user) {
        String sql = "INSERT INTO users(name, email, phone, password, address, role, status) VALUES (?, ?, ?, ?, ?, 'customer', 1)";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, user.getName());
                ps.setString(2, user.getEmail());
                ps.setString(3, user.getPhone());
                ps.setString(4, user.getPassword());
                ps.setString(5, user.getAddress());
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(UserImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return false;
    }

    @Override
    public List<User> findAll() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY id ASC";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return list;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql); ResultSet rs = sttm.executeQuery()) {
                while (rs.next()) {
                    list.add(new User(rs));
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(UserImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return list;
    }

    @Override
    public boolean toggleStatus(int id, boolean status) {
        String sql = "UPDATE users SET status = ? WHERE id = ? AND role != 'admin'";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setBoolean(1, status);
                sttm.setInt(2, id);
                return sttm.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(UserImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }

    @Override
    public boolean updateProfile(int id, String name, String phone, String address) {
        String sql = "UPDATE users SET name = ?, phone = ?, address = ? WHERE id = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setString(1, name);
                sttm.setString(2, phone);
                sttm.setString(3, address);
                sttm.setInt(4, id);
                return sttm.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(UserImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }

    @Override
    public boolean updatePassword(int id, String hashedPassword) {
        String sql = "UPDATE users SET password = ? WHERE id = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setString(1, hashedPassword);
                sttm.setInt(2, id);
                return sttm.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(UserImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }
}
