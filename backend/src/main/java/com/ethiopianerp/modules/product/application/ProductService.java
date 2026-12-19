package com.ethiopianerp.modules.product.application;

import com.ethiopianerp.modules.product.api.dto.*;
import com.ethiopianerp.modules.product.infrastructure.entity.*;
import com.ethiopianerp.modules.product.infrastructure.repository.*;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Locale;

@Service
@Transactional
public class ProductService {
    private final JpaProductRepository products;
    private final JpaProductCategoryRepository categories;
    private final JpaUnitOfMeasureRepository units;

    public ProductService(JpaProductRepository products,
                          JpaProductCategoryRepository categories,
                          JpaUnitOfMeasureRepository units) {
        this.products = products;
        this.categories = categories;
        this.units = units;
    }

    public ProductResponse create(CreateProductRequest request) {
        validateType(request.productType());
        if (products.existsBySkuIgnoreCase(request.sku().trim())) {
            throw new IllegalArgumentException("SKU already exists.");
        }
        String barcode = normalizeBarcode(request.barcode());
        if (barcode != null && products.existsByBarcodeIgnoreCase(barcode)) {
            throw new IllegalArgumentException("Barcode already exists.");
        }
        ProductEntity product = new ProductEntity();
        apply(product, request.name(), request.sku(), barcode, request.description(),
              request.productType(), request.categoryId(), request.unitId(),
              request.costPrice(), request.sellingPrice(), request.imageUrl());
        return toResponse(products.save(product));
    }

    public ProductResponse update(Long id, UpdateProductRequest request) {
        validateType(request.productType());
        ProductEntity product = getEntity(id);
        String sku = request.sku().trim();
        if (products.existsBySkuIgnoreCaseAndIdNot(sku, id)) {
            throw new IllegalArgumentException("SKU already exists.");
        }
        String barcode = normalizeBarcode(request.barcode());
        if (barcode != null && products.existsByBarcodeIgnoreCaseAndIdNot(barcode, id)) {
            throw new IllegalArgumentException("Barcode already exists.");
        }
        apply(product, request.name(), sku, barcode, request.description(),
              request.productType(), request.categoryId(), request.unitId(),
              request.costPrice(), request.sellingPrice(), request.imageUrl());
        return toResponse(products.save(product));
    }

    @Transactional(readOnly = true)
    public ProductResponse getById(Long id) { return toResponse(getEntity(id)); }

    @Transactional(readOnly = true)
    public List<ProductResponse> getAll(String search, String type, Boolean active, Long categoryId) {
        String query = search == null ? "" : search.trim().toLowerCase(Locale.ROOT);
        return products.findAll(Sort.by(Sort.Direction.DESC, "createdAt")).stream()
            .filter(p -> query.isEmpty()
                || (p.getName() != null && p.getName().toLowerCase(Locale.ROOT).contains(query))
                || (p.getSku() != null && p.getSku().toLowerCase(Locale.ROOT).contains(query))
                || (p.getCategory() != null && p.getCategory().getName().toLowerCase(Locale.ROOT).contains(query)))
            .filter(p -> type == null || type.isBlank() || p.getProductType().equalsIgnoreCase(type))
            .filter(p -> active == null || p.isActive() == active)
            .filter(p -> categoryId == null || (p.getCategory() != null && p.getCategory().getId().equals(categoryId)))
            .map(this::toResponse).toList();
    }

    public ProductResponse setActive(Long id, boolean active) {
        ProductEntity product = getEntity(id);
        product.setActive(active);
        return toResponse(products.save(product));
    }

    private void apply(ProductEntity p, String name, String sku, String barcode,
                       String description, String type, Long categoryId, Long unitId,
                       java.math.BigDecimal cost, java.math.BigDecimal selling, String imageUrl) {
        p.setName(name == null ? null : name.trim());
        p.setSku(sku.trim());
        p.setBarcode(barcode);
        p.setDescription(description);
        p.setProductType(type.toUpperCase(Locale.ROOT));
        p.setCostPrice(cost);
        p.setSellingPrice(selling);
        p.setImageUrl(imageUrl);

        if (categoryId == null) {
            p.setCategory(null);
        } else {
            ProductCategoryEntity category = categories.findById(categoryId)
                .orElseThrow(() -> new IllegalArgumentException("Category not found."));
            if (!category.isActive()) throw new IllegalArgumentException("Category is inactive.");
            p.setCategory(category);
        }

        UnitOfMeasureEntity unit = units.findById(unitId)
            .orElseThrow(() -> new IllegalArgumentException("Unit of measure not found."));
        if (!unit.isActive()) throw new IllegalArgumentException("Unit of measure is inactive.");
        p.setUnit(unit);
    }

    private void validateType(String type) {
        if (type == null || !(type.equalsIgnoreCase("GOODS") || type.equalsIgnoreCase("SERVICE"))) {
            throw new IllegalArgumentException("Product type must be GOODS or SERVICE.");
        }
    }

    private String normalizeBarcode(String barcode) {
        return barcode == null || barcode.isBlank() ? null : barcode.trim();
    }

    private ProductEntity getEntity(Long id) {
        return products.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Product not found."));
    }

    private ProductResponse toResponse(ProductEntity p) {
        return new ProductResponse(p.getId(), p.getName(), p.getSku(), p.getBarcode(),
            p.getDescription(), p.getProductType(),
            p.getCategory() == null ? null : p.getCategory().getId(),
            p.getCategory() == null ? null : p.getCategory().getName(),
            p.getUnit().getId(), p.getUnit().getName(), p.getUnit().getAbbreviation(),
            p.getCostPrice(), p.getSellingPrice(), p.getImageUrl(), p.isActive(),
            p.getCreatedAt(), p.getUpdatedAt());
    }
}
