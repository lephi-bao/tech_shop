package data.dao;

import java.util.List;
import model.User;

public interface UserDao {

    User findByEmailOrPhone(String loginId);

    boolean existsByEmailOrPhone(String email, String phone);

    boolean insert(User user);

    List<User> findAll();

    boolean toggleStatus(int id, boolean status);

    boolean updateProfile(int id, String name, String phone, String address);

    boolean updatePassword(int id, String hashedPassword);
}
