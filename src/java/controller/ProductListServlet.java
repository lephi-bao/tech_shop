package controller;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import model.Brand;
import model.Category;
import model.Product;

@WebServlet(name = "ProductListServlet", urlPatterns = {"/products"})
public class ProductListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("q");
        String catParam = request.getParameter("category");
        String brandParam = request.getParameter("brand");
        String priceRange = request.getParameter("priceRange");
        String minPriceParam = request.getParameter("minPrice");
        String maxPriceParam = request.getParameter("maxPrice");
        String inStockParam = request.getParameter("inStock");
        String sort = request.getParameter("sort");
        String pageParam = request.getParameter("page");

        Integer categoryId = (catParam != null && catParam.matches("\\d+")) ? Integer.parseInt(catParam) : null;
        Integer brandId = (brandParam != null && brandParam.matches("\\d+")) ? Integer.parseInt(brandParam) : null;
        boolean inStockOnly = "1".equals(inStockParam) || "true".equalsIgnoreCase(inStockParam) || "on".equalsIgnoreCase(inStockParam);

        BigDecimal minPrice = null;
        BigDecimal maxPrice = null;
        if (priceRange != null && !priceRange.isBlank()) {
            switch (priceRange) {
                case "under_1m":
                    maxPrice = new BigDecimal("1000000");
                    break;
                case "1m_3m":
                    minPrice = new BigDecimal("1000000");
                    maxPrice = new BigDecimal("3000000");
                    break;
                case "3m_7m":
                    minPrice = new BigDecimal("3000000");
                    maxPrice = new BigDecimal("7000000");
                    break;
                case "over_7m":
                    minPrice = new BigDecimal("7000000");
                    break;
            }
        } else {
            minPrice = parsePriceSafe(minPriceParam);
            maxPrice = parsePriceSafe(maxPriceParam);
            if (minPrice != null && maxPrice != null && minPrice.compareTo(maxPrice) > 0) {
                BigDecimal tmp = minPrice;
                minPrice = maxPrice;
                maxPrice = tmp;
            }
        }

        List<Category> categories = Database.getCategoryDao().findAll();
        List<Brand> brands = Database.getBrandDao().findAll();

        Category currentCategory = null;
        if (categoryId != null) {
            for (Category c : categories) {
                if (c.getId() == categoryId) {
                    currentCategory = c;
                    break;
                }
            }
        }

        Brand currentBrand = null;
        if (brandId != null) {
            for (Brand b : brands) {
                if (b.getId() == brandId) {
                    currentBrand = b;
                    break;
                }
            }
        }

        List<Product> filtered = Database.getProductDao()
                .searchAndFilter(keyword, categoryId, brandId, minPrice, maxPrice, inStockOnly, sort);

        int pageSize = 9;
        int currentPage = (pageParam != null && pageParam.matches("\\d+")) ? Math.max(1, Integer.parseInt(pageParam)) : 1;
        int totalItems = filtered.size();
        int totalPages = (int) Math.ceil((double) totalItems / pageSize);
        if (currentPage > totalPages && totalPages > 0) {
            currentPage = totalPages;
        }

        int fromIndex = (currentPage - 1) * pageSize;
        int toIndex = Math.min(fromIndex + pageSize, totalItems);
        List<Product> pagedProducts = (fromIndex < totalItems) ? filtered.subList(fromIndex, toIndex) : List.of();

        boolean hasActiveFilters = (keyword != null && !keyword.isBlank())
                || categoryId != null
                || brandId != null
                || (priceRange != null && !priceRange.isBlank())
                || minPrice != null
                || maxPrice != null
                || inStockOnly
                || (sort != null && !sort.isBlank() && !"newest".equals(sort));

        request.setAttribute("products", pagedProducts);
        request.setAttribute("totalItems", totalItems);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("categories", categories);
        request.setAttribute("brands", brands);
        request.setAttribute("currentCategory", currentCategory);
        request.setAttribute("currentBrand", currentBrand);
        request.setAttribute("inStockOnly", inStockOnly);
        request.setAttribute("hasActiveFilters", hasActiveFilters);
        request.setAttribute("title", "Kho linh kiện & phụ kiện");
        request.getRequestDispatcher("/views/products.jsp").forward(request, response);
    }

    private BigDecimal parsePriceSafe(String raw) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        String cleaned = raw.trim().replaceAll("[.,\\s]", "");
        if (!cleaned.matches("\\d+")) {
            return null;
        }
        try {
            return new BigDecimal(cleaned);
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
