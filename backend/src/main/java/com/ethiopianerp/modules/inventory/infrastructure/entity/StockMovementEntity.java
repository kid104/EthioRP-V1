package com.ethiopianerp.modules.inventory.infrastructure.entity;

import com.ethiopianerp.modules.product.infrastructure.entity.ProductEntity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "stock_movements")
public class StockMovementEntity {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id;
    @ManyToOne(fetch = FetchType.LAZY, optional = false) @JoinColumn(name = "product_id", nullable = false) private ProductEntity product;
    @ManyToOne(fetch = FetchType.LAZY, optional = false) @JoinColumn(name = "warehouse_id", nullable = false) private WarehouseEntity warehouse;
    @Column(name = "movement_type", nullable = false, length = 20) private String movementType;
    @Column(nullable = false, precision = 18, scale = 3) private BigDecimal quantity;
    @Column(name = "quantity_before", nullable = false, precision = 18, scale = 3) private BigDecimal quantityBefore;
    @Column(name = "quantity_after", nullable = false, precision = 18, scale = 3) private BigDecimal quantityAfter;
    @Column(length = 500) private String reason;
    @Column(name = "reference_number", length = 100) private String referenceNumber;
    @Column(name = "created_at", updatable = false) private LocalDateTime createdAt;
    @PrePersist void onCreate() { createdAt = LocalDateTime.now(); }
    public Long getId() { return id; }
    public ProductEntity getProduct() { return product; }
    public void setProduct(ProductEntity v) { product = v; }
    public WarehouseEntity getWarehouse() { return warehouse; }
    public void setWarehouse(WarehouseEntity v) { warehouse = v; }
    public String getMovementType() { return movementType; }
    public void setMovementType(String v) { movementType = v; }
    public BigDecimal getQuantity() { return quantity; }
    public void setQuantity(BigDecimal v) { quantity = v; }
    public BigDecimal getQuantityBefore() { return quantityBefore; }
    public void setQuantityBefore(BigDecimal v) { quantityBefore = v; }
    public BigDecimal getQuantityAfter() { return quantityAfter; }
    public void setQuantityAfter(BigDecimal v) { quantityAfter = v; }
    public String getReason() { return reason; }
    public void setReason(String v) { reason = v; }
    public String getReferenceNumber() { return referenceNumber; }
    public void setReferenceNumber(String v) { referenceNumber = v; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}
