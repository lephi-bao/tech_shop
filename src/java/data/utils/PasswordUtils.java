package data.utils;

import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.KeySpec;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

public class PasswordUtils {

    private static final String PBKDF2_PREFIX = "pbkdf2";
    private static final int PBKDF2_ITERATIONS = 100_000;
    private static final int PBKDF2_KEY_LENGTH = 256;

    public static String hashPassword(String rawPassword) {
        byte[] salt = new byte[16];
        new SecureRandom().nextBytes(salt);
        String saltBase64 = Base64.getEncoder().encodeToString(salt);
        String hashBase64 = pbkdf2WithSalt(rawPassword, salt, PBKDF2_ITERATIONS);
        return PBKDF2_PREFIX + ":" + PBKDF2_ITERATIONS + ":" + saltBase64 + ":" + hashBase64;
    }

    public static boolean verifyPassword(String rawPassword, String storedPassword) {
        if (rawPassword == null || storedPassword == null || !storedPassword.contains(":")) {
            return false;
        }
        try {
            if (storedPassword.startsWith(PBKDF2_PREFIX + ":")) {
                String[] parts = storedPassword.split(":", 4);
                if (parts.length != 4) {
                    return false;
                }
                int iterations = Integer.parseInt(parts[1]);
                byte[] salt = Base64.getDecoder().decode(parts[2]);
                String expectedHash = pbkdf2WithSalt(rawPassword, salt, iterations);
                return MessageDigest.isEqual(
                        expectedHash.getBytes(StandardCharsets.UTF_8),
                        parts[3].getBytes(StandardCharsets.UTF_8)
                );
            }

            // Tương thích ngược với định dạng cũ: saltBase64:sha256Hex
            String[] parts = storedPassword.split(":", 2);
            byte[] salt = Base64.getDecoder().decode(parts[0]);
            String expectedHash = sha256WithSalt(rawPassword, salt);
            return MessageDigest.isEqual(
                    expectedHash.getBytes(StandardCharsets.UTF_8),
                    parts[1].getBytes(StandardCharsets.UTF_8)
            );
        } catch (IllegalArgumentException e) {
            return false;
        }
    }

    private static String pbkdf2WithSalt(String password, byte[] salt, int iterations) {
        try {
            KeySpec spec = new PBEKeySpec(password.toCharArray(), salt, iterations, PBKDF2_KEY_LENGTH);
            SecretKeyFactory factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256");
            byte[] hashed = factory.generateSecret(spec).getEncoded();
            return Base64.getEncoder().encodeToString(hashed);
        } catch (GeneralSecurityException e) {
            throw new RuntimeException("Không tìm thấy thuật toán PBKDF2WithHmacSHA256", e);
        }
    }

    private static String sha256WithSalt(String password, byte[] salt) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            md.update(salt);
            byte[] hashed = md.digest(password.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : hashed) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("Không tìm thấy thuật toán SHA-256", e);
        }
    }
}