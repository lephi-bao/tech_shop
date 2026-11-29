package data.impl;

import data.dao.OrderDao;
import data.driver.MySQLDriver;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.CartItem;
import model.Order;
import model.OrderDetail;

public class OrderImpl implements OrderDao {

    @Override
    public int createOrder(Order order, List<CartItem> cart) {
        String sqlOrder = "INSERT INTO orders (id_user, receiver_name, phone, address, note, total, payment_method, payment_status, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String sqlDetail = "INSERT INTO order_details (id_order, id_product, product_name, sku, price, quantity) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        String sqlStock = "UPDATE products SET quantity = quantity - ? WHERE id = ? AND quantity >= ?";
        String sqlClearCart = "DELETE FROM cart_items WHERE id_user = ?";

        Connection conn = null;
        try {
            conn = MySQLDriver.getConnection();
            if (conn == null) {
                return -1;
            }

            conn.setAutoCommit(false);

            int orderId = -1;
            try (PreparedStatement psOrder = conn.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS)) {
                psOrder.setInt(1, order.getId_user());
                psOrder.setString(2, order.getReceiver_name());
                psOrder.setString(3, order.getPhone());
                psOrder.setString(4, order.getAddress());
                psOrder.setString(5, order.getNote());
                psOrder.setBigDecimal(6, order.getTotal());
                psOrder.setString(7, order.getPayment_method());
                psOrder.setString(8, order.getPayment_status());
                psOrder.setString(9, "PENDING");

                if (psOrder.executeUpdate() == 0) {
                    conn.rollback();
                    return -1;
                }
                try (ResultSet keys = psOrder.getGeneratedKeys()) {
                    if (keys.next()) {
                        orderId = keys.getInt(1);
                    }
                }
            }

            if (orderId <= 0) {
                conn.rollback();
                return -1;
            }

            try (PreparedStatement psDetail = conn.prepareStatement(sqlDetail); PreparedStatement psStock = conn.prepareStatement(sqlStock)) {
                for (CartItem item : cart) {
                    psStock.setInt(1, item.getQuantity());
                    psStock.setInt(2, item.getProduct().getId());
                    psStock.setInt(3, item.getQuantity());
                    if (psStock.executeUpdate() == 0) {
                        conn.rollback();
                        return -1;
                    }

                    psDetail.setInt(1, orderId);
                    psDetail.setInt(2, item.getProduct().getId());
                    psDetail.setString(3, item.getProduct().getName());
                    psDetail.setString(4, item.getProduct().getSku());
                    psDetail.setBigDecimal(5, item.getProduct().getPrice());
                    psDetail.setInt(6, item.getQuantity());
                    psDetail.addBatch();
                }
                psDetail.executeBatch();
            }

            try (PreparedStatement psClearCart = conn.prepareStatement(sqlClearCart)) {
                psClearCart.setInt(1, order.getId_user());
                psClearCart.executeUpdate();
            }

            conn.commit();
            return orderId;
        } catch (SQLException ex) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                }
            }
            Logger.getLogger(OrderImpl.class.getName()).log(Level.SEVERE, "Lỗi tạo đơn hàng", ex);
            return -1;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    @Override
    public List<Order> findByUserId(int userId) {
        List<Order> orders = new ArrayList<>();
        String sqlOrders = "SELECT * FROM orders WHERE id_user = ? ORDER BY id DESC";

        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return orders;
            }

            try (PreparedStatement psOrder = conn.prepareStatement(sqlOrders)) {
                psOrder.setInt(1, userId);
                try (ResultSet rsOrder = psOrder.executeQuery()) {
                    while (rsOrder.next()) {
                        orders.add(new Order(rsOrder));
                    }
                }
            }

            attachOrderDetails(conn, orders);
        } catch (SQLException ex) {
            Logger.getLogger(OrderImpl.class.getName()).log(Level.SEVERE, "Lỗi lấy lịch sử đơn hàng", ex);
        }
        return orders;
    }

    @Override
    public boolean cancelOrderAndRestock(int orderId, Integer userIdOrNull) {
        String sqlCheck = (userIdOrNull != null)
                ? "SELECT status FROM orders WHERE id = ? AND id_user = ? FOR UPDATE"
                : "SELECT status FROM orders WHERE id = ? FOR UPDATE";
        String sqlItems = "SELECT id_product, quantity FROM order_details WHERE id_order = ?";
        String sqlRestock = "UPDATE products SET quantity = quantity + ? WHERE id = ?";
        String sqlCancel = "UPDATE orders SET status = 'CANCELLED', "
                + "payment_status = CASE WHEN payment_status = 'PENDING_VERIFY' THEN 'UNPAID' ELSE payment_status END "
                + "WHERE id = ?";

        Connection conn = null;
        try {
            conn = MySQLDriver.getConnection();
            if (conn == null) {
                return false;
            }
            conn.setAutoCommit(false);

            try (PreparedStatement psCheck = conn.prepareStatement(sqlCheck)) {
                psCheck.setInt(1, orderId);
                if (userIdOrNull != null) {
                    psCheck.setInt(2, userIdOrNull);
                }
                try (ResultSet rs = psCheck.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return false;
                    }
                    String currentStatus = rs.getString("status");
                    if ("CANCELLED".equalsIgnoreCase(currentStatus)
                            || (userIdOrNull != null && !"PENDING".equalsIgnoreCase(currentStatus))) {
                        conn.rollback();
                        return false;
                    }
                }
            }

            try (PreparedStatement psItems = conn.prepareStatement(sqlItems); PreparedStatement psRestock = conn.prepareStatement(sqlRestock)) {
                psItems.setInt(1, orderId);
                try (ResultSet rs = psItems.executeQuery()) {
                    while (rs.next()) {
                        psRestock.setInt(1, rs.getInt("quantity"));
                        psRestock.setInt(2, rs.getInt("id_product"));
                        psRestock.addBatch();
                    }
                    psRestock.executeBatch();
                }
            }

            try (PreparedStatement psCancel = conn.prepareStatement(sqlCancel)) {
                psCancel.setInt(1, orderId);
                psCancel.executeUpdate();
            }

            conn.commit();
            return true;
        } catch (SQLException ex) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                }
            }
            Logger.getLogger(OrderImpl.class.getName()).log(Level.SEVERE, "Lỗi hủy đơn và hoàn kho", ex);
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    @Override
    public List<Order> findAll() {
        List<Order> orders = new ArrayList<>();
        String sqlOrders = "SELECT * FROM orders ORDER BY id DESC";

        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return orders;
            }

            try (PreparedStatement psOrder = conn.prepareStatement(sqlOrders); ResultSet rsOrder = psOrder.executeQuery()) {
                while (rsOrder.next()) {
                    orders.add(new Order(rsOrder));
                }
            }

            attachOrderDetails(conn, orders);
        } catch (SQLException ex) {
            Logger.getLogger(OrderImpl.class.getName()).log(Level.SEVERE, "Lỗi lấy danh sách đơn hàng admin", ex);
        }
        return orders;
    }

    private void attachOrderDetails(Connection conn, List<Order> orders) throws SQLException {
        if (orders.isEmpty()) {
            return;
        }

        String placeholders = String.join(",", Collections.nCopies(orders.size(), "?"));
        String sqlDetails = "SELECT od.*, p.image AS product_image "
                + "FROM order_details od "
                + "LEFT JOIN products p ON od.id_product = p.id "
                + "WHERE od.id_order IN (" + placeholders + ") "
                + "ORDER BY od.id ASC";

        Map<Integer, List<OrderDetail>> detailMap = new HashMap<>();
        try (PreparedStatement psDetail = conn.prepareStatement(sqlDetails)) {
            for (int i = 0; i < orders.size(); i++) {
                psDetail.setInt(i + 1, orders.get(i).getId());
            }
            try (ResultSet rsDetail = psDetail.executeQuery()) {
                while (rsDetail.next()) {
                    OrderDetail detail = new OrderDetail(rsDetail);
                    detailMap.computeIfAbsent(detail.getId_order(), k -> new ArrayList<>()).add(detail);
                }
            }
        }

        for (Order order : orders) {
            order.setDetails(detailMap.getOrDefault(order.getId(), new ArrayList<>()));
        }
    }

    @Override
    public boolean updateOrderStatus(int orderId, String status, String paymentStatus) {
        String sql = "UPDATE orders SET status = ?, payment_status = ? WHERE id = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                sttm.setString(1, status);
                sttm.setString(2, paymentStatus);
                sttm.setInt(3, orderId);
                return sttm.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(OrderImpl.class.getName()).log(Level.SEVERE, "Lỗi cập nhật trạng thái đơn hàng", ex);
            return false;
        }
    }

    @Override
    public BigDecimal getTotalRevenue() {
        String sql = "SELECT COALESCE(SUM(total), 0) FROM orders WHERE payment_status = 'PAID' AND status != 'CANCELLED'";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return BigDecimal.ZERO;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql); ResultSet rs = sttm.executeQuery()) {
                if (rs.next()) {
                    return rs.getBigDecimal(1);
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(OrderImpl.class.getName()).log(Level.SEVERE, "Lỗi tính tổng doanh thu", ex);
        }
        return BigDecimal.ZERO;
    }

    @Override
    public int countOrdersByStatus(String status) {
        String sql = (status == null || status.isBlank())
                ? "SELECT COUNT(*) FROM orders"
                : "SELECT COUNT(*) FROM orders WHERE status = ?";
        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return 0;
            }
            try (PreparedStatement sttm = conn.prepareStatement(sql)) {
                if (status != null && !status.isBlank()) {
                    sttm.setString(1, status);
                }
                try (ResultSet rs = sttm.executeQuery()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(OrderImpl.class.getName()).log(Level.SEVERE, "Lỗi đếm đơn hàng", ex);
        }
        return 0;
    }

    @Override
    public boolean confirmQrPayment(int orderId, BigDecimal paidAmount) {
        if (orderId <= 0 || paidAmount == null) {
            return false;
        }
        String sqlSelect = "SELECT total, payment_method, payment_status, status FROM orders WHERE id = ?";
        String sqlUpdate = "UPDATE orders SET payment_status = 'PAID', "
                + "status = CASE WHEN status = 'PENDING' THEN 'CONFIRMED' ELSE status END "
                + "WHERE id = ?";

        try (Connection conn = MySQLDriver.getConnection()) {
            if (conn == null) {
                return false;
            }
            try (PreparedStatement psSelect = conn.prepareStatement(sqlSelect)) {
                psSelect.setInt(1, orderId);
                try (ResultSet rs = psSelect.executeQuery()) {
                    if (!rs.next()) {
                        return false;
                    }
                    BigDecimal orderTotal = rs.getBigDecimal("total");
                    String method = rs.getString("payment_method");
                    String payStatus = rs.getString("payment_status");
                    String orderStatus = rs.getString("status");

                    // Đã thanh toán trước đó -> trả về true để webhook không retry
                    if ("PAID".equalsIgnoreCase(payStatus)) {
                        return true;
                    }
                    if (!"QR".equalsIgnoreCase(method)
                            || !"PENDING_VERIFY".equalsIgnoreCase(payStatus)
                            || "CANCELLED".equalsIgnoreCase(orderStatus)) {
                        return false;
                    }
                    if (orderTotal != null && paidAmount.compareTo(orderTotal) < 0) {
                        return false; // Chuyển thiếu tiền -> giữ nguyên PENDING_VERIFY để admin kiểm tra
                    }
                }
            }

            try (PreparedStatement psUpdate = conn.prepareStatement(sqlUpdate)) {
                psUpdate.setInt(1, orderId);
                return psUpdate.executeUpdate() > 0;
            }
        } catch (SQLException ex) {
            Logger.getLogger(OrderImpl.class.getName()).log(Level.SEVERE, "Lỗi xác nhận thanh toán QR qua webhook", ex);
            return false;
        }
    }
}
