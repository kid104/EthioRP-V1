package com.ethiopianerp.modules.inventory.api;

import com.ethiopianerp.modules.inventory.api.dto.CreateWarehouseRequest;
import com.ethiopianerp.modules.inventory.api.dto.StockTransactionRequest;
import com.ethiopianerp.modules.inventory.api.dto.InventoryDtos.*;
import com.ethiopianerp.modules.inventory.application.InventoryService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/v1/inventory")
public class InventoryController {
    private final InventoryService service;

    public InventoryController(InventoryService service) {
        this.service = service;
    }

    @GetMapping("/summary")
    public SummaryResponse summary() {
        return service.summary();
    }

    @GetMapping("/warehouses")
    public List<WarehouseResponse> warehouses() {
        return service.getWarehouses();
    }

    @PostMapping("/warehouses")
    public WarehouseResponse createWarehouse(@Valid @RequestBody CreateWarehouseRequest request) {
        return service.createWarehouse(request);
    }

    @GetMapping("/balances")
    public List<StockBalanceResponse> balances(
            @RequestParam(required = false) Long warehouseId,
            @RequestParam(required = false) String search) {
        return service.getBalances(warehouseId, search);
    }

    @GetMapping("/movements")
    public List<MovementResponse> movements(@RequestParam(required = false) Long productId) {
        return service.getMovements(productId);
    }

    @PostMapping("/transactions")
    public MovementResponse transact(@Valid @RequestBody StockTransactionRequest request) {
        return service.transact(request);
    }
}
