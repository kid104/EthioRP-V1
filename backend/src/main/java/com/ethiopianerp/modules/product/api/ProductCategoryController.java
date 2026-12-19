package com.ethiopianerp.modules.product.api;

import com.ethiopianerp.modules.product.infrastructure.repository.*;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class ProductCategoryController {
    private final JpaProductCategoryRepository categories;
    private final JpaUnitOfMeasureRepository units;

    public ProductCategoryController(JpaProductCategoryRepository categories, JpaUnitOfMeasureRepository units) {
        this.categories = categories;
        this.units = units;
    }

    @GetMapping("/product-categories")
    public List<Map<String, Object>> getCategories() {
        return categories.findByActiveTrueOrderByNameAsc().stream()
            .map(c -> Map.<String, Object>of("id", c.getId(), "name", c.getName(),
                "description", c.getDescription() == null ? "" : c.getDescription()))
            .toList();
    }

    @GetMapping("/units-of-measure")
    public List<Map<String, Object>> getUnits() {
        return units.findByActiveTrueOrderByNameAsc().stream()
            .map(u -> Map.<String, Object>of("id", u.getId(), "name", u.getName(),
                "abbreviation", u.getAbbreviation()))
            .toList();
    }
}
