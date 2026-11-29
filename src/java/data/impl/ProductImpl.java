package data.impl;

import data.dao.ProductDao;
import data.driver.MySQLDriver;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Product;

public class ProductImpl implements ProductDao {

    @Override
    public List<Product> findAll() {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT p.*, c.name AS category_name, b.name AS brand_name "
                + "FROM products p "
                + "LEFT JOIN categories c ON p.id_category = c.id "
                + "LEFT JOIN brands b ON p.id_brand = b.id "
                + "WHERE p.status = 1 ORDER BY p.id ASC";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return list;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql); ResultSet rs = sttm.executeQuery()) {
                while (rs.next()) {
                    list.add(new Product(rs));
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, "Lỗi lấy danh sách sản phẩm", ex);
        }
        return list;
    }

    @Override
    public Product findById(int id) {
        String sql = "SELECT p.*, c.name AS category_name, b.name AS brand_name "
                + "FROM products p "
                + "LEFT JOIN categories c ON p.id_category = c.id "
                + "LEFT JOIN brands b ON p.id_brand = b.id "
                + "WHERE p.id = ? AND p.status = 1";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return null;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setInt(1, id);
                try (ResultSet rs = sttm.executeQuery()) {
                    if (rs.next()) {
                        return new Product(rs);
                    }
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, "Lỗi lấy chi tiết sản phẩm", ex);
        }
        return null;
    }

    @Override
    public List<Product> findAllForAdmin() {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT p.*, c.name AS category_name, b.name AS brand_name "
                + "FROM products p "
                + "LEFT JOIN categories c ON p.id_category = c.id "
                + "LEFT JOIN brands b ON p.id_brand = b.id "
                + "ORDER BY p.id ASC";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return list;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql); ResultSet rs = sttm.executeQuery()) {
                while (rs.next()) {
                    list.add(new Product(rs));
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return list;
    }

    @Override
    public Product findByIdForAdmin(int id) {
        String sql = "SELECT p.*, c.name AS category_name, b.name AS brand_name "
                + "FROM products p "
                + "LEFT JOIN categories c ON p.id_category = c.id "
                + "LEFT JOIN brands b ON p.id_brand = b.id "
                + "WHERE p.id = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return null;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setInt(1, id);
                try (ResultSet rs = sttm.executeQuery()) {
                    if (rs.next()) {
                        return new Product(rs);
                    }
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return null;
    }

    @Override
    public boolean insert(Product p) {
        String sql = "INSERT INTO products (id_category, id_brand, sku, name, price, quantity, image, description, specs, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setInt(1, p.getId_category());
                Integer brandId = p.getId_brand();
                if (brandId != null && brandId > 0) {
                    sttm.setInt(2, brandId);
                } else {
                    sttm.setNull(2, java.sql.Types.INTEGER);
                }
                sttm.setString(3, p.getSku());
                sttm.setString(4, p.getName());
                sttm.setBigDecimal(5, p.getPrice());
                sttm.setInt(6, p.getQuantity());
                sttm.setString(7, p.getImage());
                sttm.setString(8, p.getDescription());
                sttm.setString(9, p.getSpecs());
                sttm.setBoolean(10, p.isStatus());
                return sttm.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }

    @Override
    public boolean update(Product p) {
        String sql = "UPDATE products SET id_category = ?, id_brand = ?, sku = ?, name = ?, price = ?, "
                + "quantity = ?, image = ?, description = ?, specs = ?, status = ? WHERE id = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setInt(1, p.getId_category());
                Integer brandId = p.getId_brand();
                if (brandId != null && brandId > 0) {
                    sttm.setInt(2, brandId);
                } else {
                    sttm.setNull(2, java.sql.Types.INTEGER);
                }
                sttm.setString(3, p.getSku());
                sttm.setString(4, p.getName());
                sttm.setBigDecimal(5, p.getPrice());
                sttm.setInt(6, p.getQuantity());
                sttm.setString(7, p.getImage());
                sttm.setString(8, p.getDescription());
                sttm.setString(9, p.getSpecs());
                sttm.setBoolean(10, p.isStatus());
                sttm.setInt(11, p.getId());
                return sttm.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }

    @Override
    public boolean toggleStatus(int id, boolean status) {
        String sql = "UPDATE products SET status = ? WHERE id = ?";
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
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
            return false;
        }
    }

    @Override
    public List<Product> searchAndFilter(String keyword, Integer categoryId, Integer brandId,
            BigDecimal minPrice, BigDecimal maxPrice, String sort) {
        return searchAndFilter(keyword, categoryId, brandId, minPrice, maxPrice, false, sort);
    }

    @Override
    public List<Product> searchAndFilter(String keyword, Integer categoryId, Integer brandId,
            BigDecimal minPrice, BigDecimal maxPrice, boolean inStockOnly, String sort) {
        List<Product> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT p.*, c.name AS category_name, b.name AS brand_name "
                + "FROM products p "
                + "LEFT JOIN categories c ON p.id_category = c.id "
                + "LEFT JOIN brands b ON p.id_brand = b.id "
                + "WHERE p.status = 1 "
        );
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.isBlank()) {
            sql.append("AND (p.name LIKE ? OR p.sku LIKE ? OR p.specs LIKE ? OR b.name LIKE ?) ");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }
        if (categoryId != null && categoryId > 0) {
            sql.append("AND p.id_category = ? ");
            params.add(categoryId);
        }
        if (brandId != null && brandId > 0) {
            sql.append("AND p.id_brand = ? ");
            params.add(brandId);
        }
        if (minPrice != null) {
            sql.append("AND p.price >= ? ");
            params.add(minPrice);
        }
        if (maxPrice != null) {
            sql.append("AND p.price <= ? ");
            params.add(maxPrice);
        }
        if (inStockOnly) {
            sql.append("AND p.quantity > 0 ");
        }

        if ("price_asc".equals(sort)) {
            sql.append("ORDER BY p.price ASC, p.id DESC");
        } else if ("price_desc".equals(sort)) {
            sql.append("ORDER BY p.price DESC, p.id DESC");
        } else if ("name_asc".equals(sort)) {
            sql.append("ORDER BY p.name ASC");
        } else {
            sql.append("ORDER BY p.id DESC");
        }

        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return list;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql.toString())) {
                for (int i = 0; i < params.size(); i++) {
                    sttm.setObject(i + 1, params.get(i));
                }
                try (ResultSet rs = sttm.executeQuery()) {
                    while (rs.next()) {
                        list.add(new Product(rs));
                    }
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, "Lỗi lọc sản phẩm", ex);
        }
        return list;
    }

    @Override
    public boolean addStock(int id, int amount) {
        String sql = "UPDATE products SET quantity = quantity + ? WHERE id = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setInt(1, amount);
                sttm.setInt(2, id);
                return sttm.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, "Lỗi nhập thêm kho", ex);
            return false;
        }
    }

    @Override
    public boolean delete(int id) {
        String sql = "DELETE FROM products WHERE id = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, id);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, "Không thể xóa sản phẩm", ex);
            return false;
        }
    }
}
