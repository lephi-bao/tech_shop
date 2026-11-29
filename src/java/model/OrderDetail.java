package model;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;

public class OrderDetail {
    private int id;
    private int id_order;
    private int id_product;
    private String product_name;
    private String sku;
    private BigDecimal price;
    private int quantity;
    // Thuộc tính phụ lấy ảnh từ bảng products khi JOIN
    private String product_image;

    public OrderDetail() {
    }

    public OrderDetail(ResultSet rs) throws SQLException {
        this.id = rs.getInt("id");
        this.id_order = rs.getInt("id_order");
        this.id_product = rs.getInt("id_product");
        this.product_name = rs.getString("product_name");
        this.sku = rs.getString("sku");
        this.price = rs.getBigDecimal("price");
        this.quantity = rs.getInt("quantity");
        this.product_image = rs.getString("product_image");
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getId_order() { return id_order; }
    public void setId_order(int id_order) { this.id_order = id_order; }

    public int getId_product() { return id_product; }
    public void setId_product(int id_product) { this.id_product = id_product; }

    public String getProduct_name() { return product_name; }
    public void setProduct_name(String product_name) { this.product_name = product_name; }

    public String getSku() { return sku; }
    public void setSku(String sku) { this.sku = sku; }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public String getProduct_image() { return product_image; }
    public void setProduct_image(String product_image) { this.product_image = product_image; }

    public BigDecimal getSubtotal() {
        if (price == null) return BigDecimal.ZERO;
        return price.multiply(BigDecimal.valueOf(quantity));
    }
}