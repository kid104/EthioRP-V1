package com.ethiopianerp.modules.inventory.infrastructure.repository;
import com.ethiopianerp.modules.inventory.infrastructure.entity.StockBalanceEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;
public interface StockBalanceRepository extends JpaRepository<StockBalanceEntity, Long> {
    Optional<StockBalanceEntity> findByProductIdAndWarehouseId(Long productId, Long warehouseId);
    List<StockBalanceEntity> findAll();
    List<StockBalanceEntity> findByWarehouseIdOrderByProduct_NameAsc(Long warehouseId);
}
