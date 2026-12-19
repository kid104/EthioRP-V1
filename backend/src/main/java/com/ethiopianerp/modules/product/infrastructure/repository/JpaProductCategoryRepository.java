package com.ethiopianerp.modules.product.infrastructure.repository;

import com.ethiopianerp.modules.product.infrastructure.entity.ProductCategoryEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface JpaProductCategoryRepository extends JpaRepository<ProductCategoryEntity, Long> {
    List<ProductCategoryEntity> findByActiveTrueOrderByNameAsc();
    boolean existsByNameIgnoreCase(String name);
}
