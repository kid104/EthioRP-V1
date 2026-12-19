package com.ethiopianerp.modules.inventory.infrastructure.repository;
import com.ethiopianerp.modules.inventory.infrastructure.entity.WarehouseEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface WarehouseRepository extends JpaRepository<WarehouseEntity, Long> {
    List<WarehouseEntity> findAllByOrderByNameAsc();
    boolean existsByCodeIgnoreCase(String code);
    boolean existsByNameIgnoreCase(String name);
}
