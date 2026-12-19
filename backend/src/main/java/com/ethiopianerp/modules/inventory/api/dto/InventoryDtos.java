package com.ethiopianerp.modules.inventory.api.dto;
import java.math.BigDecimal;
import java.time.LocalDateTime;
public final class InventoryDtos {
    private InventoryDtos() {}
    public record WarehouseResponse(Long id, String name, String code, String address, boolean active) {}
    public record StockBalanceResponse(Long productId, String productName, String sku, Long warehouseId,
        String warehouseName, BigDecimal quantity, String unitName, String unitAbbreviation) {}
    public record MovementResponse(Long id, Long productId, String productName, String sku,
        Long warehouseId, String warehouseName, String movementType, BigDecimal quantity,
        BigDecimal quantityBefore, BigDecimal quantityAfter, String reason, String referenceNumber,
        LocalDateTime createdAt) {}
    public record SummaryResponse(long trackedProducts, long lowStockItems, long warehouses,
        BigDecimal totalUnitsOnHand) {}
}
