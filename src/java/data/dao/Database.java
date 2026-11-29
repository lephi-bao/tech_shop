package data.dao;

import data.impl.BrandImpl;
import data.impl.CartImpl;
import data.impl.CategoryImpl;
import data.impl.OrderImpl;
import data.impl.ProductImpl;
import data.impl.UserImpl;

public class Database {

    private static final CategoryDao CATEGORY_DAO = new CategoryImpl();
    private static final ProductDao PRODUCT_DAO = new ProductImpl();
    private static final UserDao USER_DAO = new UserImpl();
    private static final OrderDao ORDER_DAO = new OrderImpl();
    private static final BrandDao BRAND_DAO = new BrandImpl();
    private static final CartDao CART_DAO = new CartImpl();

    public static CategoryDao getCategoryDao() {
        return CATEGORY_DAO;
    }

    public static ProductDao getProductDao() {
        return PRODUCT_DAO;
    }

    public static UserDao getUserDao() {
        return USER_DAO;
    }

    public static OrderDao getOrderDao() {
        return ORDER_DAO;
    }

    public static BrandDao getBrandDao() {
        return BRAND_DAO;
    }

    public static CartDao getCartDao() {
        return CART_DAO;
    }
}