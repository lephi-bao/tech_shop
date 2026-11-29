/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Timestamp;

/**
 *
 * @author lephi
 */
public class Product {

    private int id;
    private int id_category;
    private Integer id_brand;
    private String sku;
    private String name;
    private BigDecimal price;
    private int quantity;
    private String image;
    private String description;
    private String specs;
    private boolean status;
    private Timestamp created_at;
    private Timestamp updated_at;
    //Thuộc tính phụ khi left join với categories và brands
    private String category_name;
    private String brand_name;

    public Product(int id, int id_category, Integer id_brand, String sku, String name, BigDecimal price,
            int quantity, String image, String description, String specs, boolean status) {
        this.id = id;
        this.id_category = id_category;
        this.id_brand = id_brand;
        this.sku = sku;
        this.name = name;
        this.price = price;
        this.quantity = quantity;
        this.image = image;
        this.description = description;
        this.specs = specs;
        this.status = status;
    }

    public Product(ResultSet rs) throws SQLException {
        this.id = rs.getInt("id");
        this.id_category = rs.getInt("id_category");
        int brandId = rs.getInt("id_brand");
        this.id_brand = rs.wasNull() ? null : brandId;
        this.sku = rs.getString("sku");
        this.name = rs.getString("name");
        this.price = rs.getBigDecimal("price");
        this.quantity = rs.getInt("quantity");
        this.image = rs.getString("image");
        this.description = rs.getString("description");
        this.specs = rs.getString("specs");
        this.status = rs.getBoolean("status");
        this.created_at = rs.getTimestamp("created_at");
        this.updated_at = rs.getTimestamp("updated_at");

        if (hasColumn(rs, "category_name")) {
            this.category_name = rs.getString("category_name");
        }
        if (hasColumn(rs, "brand_name")) {
            this.brand_name = rs.getString("brand_name");
        }
    }

    private boolean hasColumn(ResultSet rs, String columnName) throws SQLException {
        ResultSetMetaData meta = rs.getMetaData();
        for (int i = 1; i <= meta.getColumnCount(); i++) {
            if (columnName.equalsIgnoreCase(meta.getColumnLabel(i))) {
                return true;
            }
        }
        return false;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getId_category() {
        return id_category;
    }

    public void setId_category(int id_category) {
        this.id_category = id_category;
    }

    public Integer getId_brand() {
        return id_brand;
    }

    public void setId_brand(Integer id_brand) {
        this.id_brand = id_brand;
    }

    public String getSku() {
        return sku;
    }

    public void setSku(String sku) {
        this.sku = sku;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getSpecs() {
        return specs;
    }

    public void setSpecs(String specs) {
        this.specs = specs;
    }

    public boolean isStatus() {
        return status;
    }

    public void setStatus(boolean status) {
        this.status = status;
    }

    public Timestamp getCreated_at() {
        return created_at;
    }

    public void setCreated_at(Timestamp created_at) {
        this.created_at = created_at;
    }

    public Timestamp getUpdated_at() {
        return updated_at;
    }

    public void setUpdated_at(Timestamp updated_at) {
        this.updated_at = updated_at;
    }

    public String getCategory_name() {
        return category_name;
    }

    public void setCategory_name(String category_name) {
        this.category_name = category_name;
    }

    public String getBrand_name() {
        return brand_name;
    }

    public void setBrand_name(String brand_name) {
        this.brand_name = brand_name;
    }

    public String getImageUrl() {
        if (image == null || image.isBlank()) {
            return "https://placehold.co/400x300?text=No+Image";
        }
        String cleanPath = image.trim();
        if (cleanPath.startsWith("http://") || cleanPath.startsWith("https://")) {
            return cleanPath;
        }
        if (cleanPath.startsWith("/")) {
            cleanPath = cleanPath.substring(1);
        }
        if (cleanPath.startsWith("uploads/") || cleanPath.startsWith("assets/") || cleanPath.startsWith("images/")) {
            return cleanPath;
        }
        return "assets/images/" + cleanPath;
    }
}
