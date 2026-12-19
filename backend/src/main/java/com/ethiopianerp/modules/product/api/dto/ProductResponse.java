package com.ethiopianerp.modules.product.api.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public record ProductResponse(
    Long id,
    String name,
    String sku,
    String barcode,
    String description,
    String productType,
    Long categoryId,
    String categoryName,
    Long unitId,
    String unitName,
    String unitAbbreviation,
    BigDecimal costPrice,
    BigDecimal sellingPrice,
    String imageUrl,
    boolean active,
    LocalDateTime createdAt,
    LocalDateTime updatedAt
) {}
