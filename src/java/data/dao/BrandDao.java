package data.dao;

import java.util.List;
import model.Brand;

public interface BrandDao {
    List<Brand> findAll();
    List<Brand> findAllForAdmin();
    boolean insert(String name, boolean status);
    boolean update(int id, String name, boolean status);
    boolean toggleStatus(int id, boolean status);
    boolean delete(int id);
}