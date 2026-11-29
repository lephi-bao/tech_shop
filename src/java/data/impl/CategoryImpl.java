package data.impl;

import data.dao.CategoryDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Category;

public class CategoryImpl implements CategoryDao {

    @Override
    public List<Category> findAll() {
        return queryCategories("SELECT * FROM categories WHERE status = 1 ORDER BY id ASC");
    }

    @Override
    public List<Category> findAllForAdmin() {
        return queryCategories("SELECT * FROM categories ORDER BY id ASC");
    }

    private List<Category> queryCategories(String sql) {
        List<Category> list = new ArrayList<>();
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return list;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql); ResultSet rs = sttm.executeQuery()) {
                while (rs.next()) {
                    list.add(new Category(rs));
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(CategoryImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return list;
    }

    @Override
    public boolean insert(String name, boolean status) {
        String sql = "INSERT INTO categories (name, status) VALUES (?, ?)";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setString(1, name);
                sttm.setBoolean(2, status);
                return sttm.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(CategoryImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }

    @Override
    public boolean update(int id, String name, boolean status) {
        String sql = "UPDATE categories SET name = ?, status = ? WHERE id = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setString(1, name);
                sttm.setBoolean(2, status);
                sttm.setInt(3, id);
                return sttm.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(CategoryImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }

    @Override
    public boolean toggleStatus(int id, boolean status) {
        String sql = "UPDATE categories SET status = ? WHERE id = ?";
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
            Logger.getLogger(CategoryImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }

    @Override
    public boolean delete(int id) {
        String sql = "DELETE FROM categories WHERE id = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, id);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(CategoryImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }
}
