package com.ethiopianerp.modules.inventory.infrastructure.repository;
import com.ethiopianerp.modules.inventory.infrastructure.entity.StockMovementEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface StockMovementRepository extends JpaRepository<StockMovementEntity, Long> {
    List<StockMovementEntity> findTop200ByOrderByCreatedAtDesc();
    List<StockMovementEntity> findTop200ByProductIdOrderByCreatedAtDesc(Long productId);
}
