package com.ethiopianerp.modules.inventory.api.dto;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
public record StockTransactionRequest(
    @NotNull Long productId,
    @NotNull Long warehouseId,
    @NotNull MovementType movementType,
    @NotNull @DecimalMin(value="0.001") BigDecimal quantity,
    @Size(max=500) String reason,
    @Size(max=100) String referenceNumber
) {
    public enum MovementType { OPENING, RECEIPT, ISSUE, ADJUSTMENT }
}
