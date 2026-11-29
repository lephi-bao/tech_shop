package data.impl;

import data.dao.CartDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.CartItem;
import model.Product;

public class CartImpl implements CartDao {

    @Override
    public List<CartItem> findByUserId(int userId) {
        List<CartItem> list = new ArrayList<>();
        String sql = "SELECT p.*, cat.name AS category_name, b.name AS brand_name, c.quantity AS cart_qty "
                + "FROM cart_items c "
                + "JOIN products p ON c.id_product = p.id "
                + "LEFT JOIN categories cat ON p.id_category = cat.id "
                + "LEFT JOIN brands b ON p.id_brand = b.id "
                + "WHERE c.id_user = ? AND p.status = 1";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return list;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Product p = new Product(rs);
                        list.add(new CartItem(p, rs.getInt("cart_qty")));
                    }
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(CartImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return list;
    }

    @Override
    public void addOrUpdate(int userId, int productId, int quantity) {
        String sql = "INSERT INTO cart_items (id_user, id_product, quantity) VALUES (?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity)";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, userId);
                ps.setInt(2, productId);
                ps.setInt(3, quantity);
                ps.executeUpdate();
            }
        } catch (SQLException ex) {
            Logger.getLogger(CartImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
    }

    @Override
    public void updateQuantity(int userId, int productId, int quantity) {
        String sql = "UPDATE cart_items SET quantity = ? WHERE id_user = ? AND id_product = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, quantity);
                ps.setInt(2, userId);
                ps.setInt(3, productId);
                ps.executeUpdate();
            }
        } catch (SQLException ex) {
            Logger.getLogger(CartImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
    }

    @Override
    public void remove(int userId, int productId) {
        String sql = "DELETE FROM cart_items WHERE id_user = ? AND id_product = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, userId);
                ps.setInt(2, productId);
                ps.executeUpdate();
            }
        } catch (SQLException ex) {
            Logger.getLogger(CartImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
    }

    @Override
    public void clearByUserId(int userId) {
        String sql = "DELETE FROM cart_items WHERE id_user = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, userId);
                ps.executeUpdate();
            }
        } catch (SQLException ex) {
            Logger.getLogger(CartImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
    }

    @Override
    public int getTotalQuantity(int userId) {
        String sql = "SELECT COALESCE(SUM(quantity), 0) FROM cart_items WHERE id_user = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return 0;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(CartImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return 0;
    }
}
