package data.dao;

import java.util.List;
import model.CartItem;

public interface CartDao {
    List<CartItem> findByUserId(int userId);
    void addOrUpdate(int userId, int productId, int quantity);
    void updateQuantity(int userId, int productId, int quantity);
    void remove(int userId, int productId);
    void clearByUserId(int userId);
    int getTotalQuantity(int userId);
}
