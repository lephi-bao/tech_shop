package data.dao;

import java.util.List;
import model.CartItem;
import model.Order;

public interface OrderDao {

    int createOrder(Order order, List<CartItem> cart);

    List<Order> findByUserId(int userId);

    boolean cancelOrderAndRestock(int orderId, Integer userIdOrNull);

    List<Order> findAll();

    boolean updateOrderStatus(int orderId, String status, String paymentStatus);

    java.math.BigDecimal getTotalRevenue();

    int countOrdersByStatus(String status);
    boolean confirmQrPayment(int orderId, java.math.BigDecimal paidAmount);
}
