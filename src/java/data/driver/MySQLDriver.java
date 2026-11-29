package data.driver;

import data.utils.Constants;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class MySQLDriver {
    public static Connection getConnection() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            return DriverManager.getConnection(Constants.DB_URL, Constants.USER, Constants.PASSWORD);
        } catch (ClassNotFoundException e) {
            System.err.println("Không tìm thấy thư viện MySQL JDBC Driver!");
            e.printStackTrace();
        } catch (SQLException e) {
            System.err.println("Kết nối MySQL thất bại! Kiểm tra lại DB_URL, USER, PASSWORD hoặc XAMPP.");
            e.printStackTrace();
        }
        return null;
    }
}