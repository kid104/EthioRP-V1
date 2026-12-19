package com.ethiopianerp.modules.product.infrastructure.repository;

import com.ethiopianerp.modules.product.infrastructure.entity.UnitOfMeasureEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface JpaUnitOfMeasureRepository extends JpaRepository<UnitOfMeasureEntity, Long> {
    List<UnitOfMeasureEntity> findByActiveTrueOrderByNameAsc();
}
