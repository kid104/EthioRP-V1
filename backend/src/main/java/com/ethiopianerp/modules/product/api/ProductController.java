package com.ethiopianerp.modules.product.api;

import com.ethiopianerp.modules.product.api.dto.*;
import com.ethiopianerp.modules.product.application.ProductService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/v1/products")
public class ProductController {
    private final ProductService service;
    public ProductController(ProductService service) { this.service = service; }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ProductResponse create(@Valid @RequestBody CreateProductRequest request) {
        return service.create(request);
    }

    @GetMapping
    public List<ProductResponse> getAll(
        @RequestParam(required = false) String search,
        @RequestParam(required = false) String type,
        @RequestParam(required = false) Boolean active,
        @RequestParam(required = false) Long categoryId) {
        return service.getAll(search, type, active, categoryId);
    }

    @GetMapping("/{id}")
    public ProductResponse getById(@PathVariable Long id) { return service.getById(id); }

    @PutMapping("/{id}")
    public ProductResponse update(@PathVariable Long id, @Valid @RequestBody UpdateProductRequest request) {
        return service.update(id, request);
    }

    @PatchMapping("/{id}/archive")
    public ProductResponse archive(@PathVariable Long id) { return service.setActive(id, false); }

    @PatchMapping("/{id}/activate")
    public ProductResponse activate(@PathVariable Long id) { return service.setActive(id, true); }
}
