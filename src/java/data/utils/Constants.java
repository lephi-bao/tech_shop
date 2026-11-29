package data.utils;

import java.io.File;
import java.io.InputStream;
import java.util.Properties;

public class Constants {

    private static final Properties PROPS = loadProperties();

    public static final String DB_URL = getConfig("DB_URL", "jdbc:mysql://localhost:3306/tech_shop");
    public static final String USER = getConfig("DB_USER", "root");
    public static final String PASSWORD = getConfig("DB_PASSWORD", "");
    public static final String UPLOAD_DIR = System.getProperty("user.home") + File.separator + "tech_shop_uploads";
    public static final String WEBHOOK_SECRET = getConfig("WEBHOOK_SECRET", "techshop_wh_secret_987654");

    // Bổ sung cấu hình VietQR
//    public static final String VIETQR_BANK_ID = getConfig("VIETQR_BANK_ID", "MB");
//    public static final String VIETQR_ACCOUNT_NO = getConfig("VIETQR_ACCOUNT_NO", "0123456789");
//    public static final String VIETQR_ACCOUNT_NAME = getConfig("VIETQR_ACCOUNT_NAME", "NGUYEN VAN A");
//    public static final String VIETQR_TEMPLATE = getConfig("VIETQR_TEMPLATE", "compact2");

    private static Properties loadProperties() {
        Properties props = new Properties();
        try (InputStream is = Thread.currentThread().getContextClassLoader().getResourceAsStream("config.properties")) {
            if (is != null) {
                props.load(is);
            }
        } catch (Exception ignored) {
        }
        return props;
    }

    private static String getConfig(String key, String defaultVal) {
        String env = System.getenv(key);
        if (env != null && !env.isBlank()) {
            return env.trim();
        }
        String prop = PROPS.getProperty(key);
        if (prop != null) {
            return prop.trim();
        }
        return defaultVal;
    }
}