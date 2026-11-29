/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package data.dao;

import java.util.List;
import model.Category;

/**
 *
 * @author lephi
 */
public interface CategoryDao {

    List<Category> findAll();

    List<Category> findAllForAdmin();

    boolean insert(String name, boolean status);

    boolean update(int id, String name, boolean status);

    boolean toggleStatus(int id, boolean status);
    boolean delete(int id);
}
