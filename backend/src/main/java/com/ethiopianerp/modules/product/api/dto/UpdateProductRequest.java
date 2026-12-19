package com.ethiopianerp.modules.product.api.dto;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public record UpdateProductRequest(
    @NotBlank @Size(max = 150) String name,
    @NotBlank @Size(max = 80) String sku,
    @Size(max = 100) String barcode,
    String description,
    @NotBlank String productType,
    Long categoryId,
    @NotNull Long unitId,
    @NotNull @DecimalMin("0.00") BigDecimal costPrice,
    @NotNull @DecimalMin("0.00") BigDecimal sellingPrice,
    String imageUrl
) {}
