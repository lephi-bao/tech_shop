/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Interface.java to edit this template
 */
package data.dao;

import java.util.List;
import model.Product;

/**
 *
 * @author lephi
 */
public interface ProductDao {

    List<Product> findAll();

    Product findById(int id);

    List<Product> findAllForAdmin();

    Product findByIdForAdmin(int id);

    boolean insert(Product p);

    boolean update(Product p);

    boolean toggleStatus(int id, boolean status);
    
    List<Product> searchAndFilter(String keyword, Integer categoryId, Integer brandId,
                              java.math.BigDecimal minPrice, java.math.BigDecimal maxPrice, String sort);

    List<Product> searchAndFilter(String keyword, Integer categoryId, Integer brandId,
                              java.math.BigDecimal minPrice, java.math.BigDecimal maxPrice,
                              boolean inStockOnly, String sort);
    boolean addStock(int id, int amount);
    boolean delete(int id);
}
