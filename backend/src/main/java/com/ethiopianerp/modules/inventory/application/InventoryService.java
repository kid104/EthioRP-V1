package com.ethiopianerp.modules.inventory.application;

import com.ethiopianerp.modules.inventory.api.dto.CreateWarehouseRequest;
import com.ethiopianerp.modules.inventory.api.dto.StockTransactionRequest;
import com.ethiopianerp.modules.inventory.api.dto.InventoryDtos.*;
import com.ethiopianerp.modules.inventory.infrastructure.entity.*;
import com.ethiopianerp.modules.inventory.infrastructure.repository.*;
import com.ethiopianerp.modules.product.infrastructure.entity.ProductEntity;
import com.ethiopianerp.modules.product.infrastructure.repository.JpaProductRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import java.math.BigDecimal;
import java.util.Comparator;
import java.util.List;

@Service
public class InventoryService {
    private final WarehouseRepository warehouses;
    private final StockBalanceRepository balances;
    private final StockMovementRepository movements;
    private final JpaProductRepository products;

    public InventoryService(WarehouseRepository warehouses, StockBalanceRepository balances,
            StockMovementRepository movements, JpaProductRepository products) {
        this.warehouses = warehouses; this.balances = balances; this.movements = movements; this.products = products;
    }

    @Transactional(readOnly = true)
    public List<WarehouseResponse> getWarehouses() {
        return warehouses.findAllByOrderByNameAsc().stream()
            .map(w -> new WarehouseResponse(w.getId(), w.getName(), w.getCode(), w.getAddress(), w.isActive())).toList();
    }

    @Transactional
    public WarehouseResponse createWarehouse(CreateWarehouseRequest request) {
        String code = request.code().trim().toUpperCase();
        if (warehouses.existsByCodeIgnoreCase(code)) throw new ResponseStatusException(HttpStatus.CONFLICT, "Warehouse code already exists");
        if (warehouses.existsByNameIgnoreCase(request.name().trim())) throw new ResponseStatusException(HttpStatus.CONFLICT, "Warehouse name already exists");
        WarehouseEntity w = new WarehouseEntity(); w.setName(request.name().trim()); w.setCode(code); w.setAddress(request.address());
        w = warehouses.save(w);
        return new WarehouseResponse(w.getId(), w.getName(), w.getCode(), w.getAddress(), w.isActive());
    }

    @Transactional(readOnly = true)
    public List<StockBalanceResponse> getBalances(Long warehouseId, String search) {
        List<StockBalanceEntity> rows = warehouseId == null ? balances.findAll() : balances.findByWarehouseIdOrderByProduct_NameAsc(warehouseId);
        String q = search == null ? "" : search.trim().toLowerCase();
        return rows.stream().filter(b -> q.isEmpty() || b.getProduct().getName().toLowerCase().contains(q)
                || b.getProduct().getSku().toLowerCase().contains(q))
            .sorted(Comparator.comparing(b -> b.getProduct().getName(), String.CASE_INSENSITIVE_ORDER))
            .map(b -> new StockBalanceResponse(b.getProduct().getId(), b.getProduct().getName(), b.getProduct().getSku(),
                b.getWarehouse().getId(), b.getWarehouse().getName(), b.getQuantity(),
                b.getProduct().getUnit().getName(), b.getProduct().getUnit().getAbbreviation())).toList();
    }

    @Transactional(readOnly = true)
    public List<MovementResponse> getMovements(Long productId) {
        List<StockMovementEntity> rows = productId == null ? movements.findTop200ByOrderByCreatedAtDesc()
                : movements.findTop200ByProductIdOrderByCreatedAtDesc(productId);
        return rows.stream().map(this::toMovement).toList();
    }

    @Transactional
    public MovementResponse transact(StockTransactionRequest request) {
        ProductEntity product = products.findById(request.productId())
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found"));
        if (!product.isActive()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Inactive products cannot receive stock movements");
        if (!"GOODS".equalsIgnoreCase(product.getProductType())) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Stock can only be tracked for goods, not services");
        WarehouseEntity warehouse = warehouses.findById(request.warehouseId())
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Warehouse not found"));
        if (!warehouse.isActive()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Warehouse is inactive");

        StockBalanceEntity balance = balances.findByProductIdAndWarehouseId(product.getId(), warehouse.getId()).orElseGet(() -> {
            StockBalanceEntity b = new StockBalanceEntity(); b.setProduct(product); b.setWarehouse(warehouse); b.setQuantity(BigDecimal.ZERO); return b;
        });
        BigDecimal before = balance.getQuantity();
        BigDecimal amount = request.quantity();
        BigDecimal after;
        switch (request.movementType()) {
            case OPENING -> {
                if (before.compareTo(BigDecimal.ZERO) != 0) throw new ResponseStatusException(HttpStatus.CONFLICT, "Opening stock can only be entered when the current balance is zero; use an adjustment instead");
                after = amount;
            }
            case RECEIPT -> after = before.add(amount);
            case ISSUE -> after = before.subtract(amount);
            case ADJUSTMENT -> after = amount;
            default -> throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Unsupported movement type");
        }
        if (after.compareTo(BigDecimal.ZERO) < 0) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Insufficient stock. Available quantity: " + before);
        balance.setQuantity(after);
        balances.save(balance);

        StockMovementEntity movement = new StockMovementEntity(); movement.setProduct(product); movement.setWarehouse(warehouse);
        movement.setMovementType(request.movementType().name()); movement.setQuantity(amount);
        movement.setQuantityBefore(before); movement.setQuantityAfter(after);
        movement.setReason(request.reason()); movement.setReferenceNumber(request.referenceNumber());
        return toMovement(movements.save(movement));
    }

    @Transactional(readOnly = true)
    public SummaryResponse summary() {
        List<StockBalanceEntity> rows = balances.findAll();
        BigDecimal total = rows.stream().map(StockBalanceEntity::getQuantity).reduce(BigDecimal.ZERO, BigDecimal::add);
        long tracked = rows.stream().filter(b -> b.getQuantity().compareTo(BigDecimal.ZERO) > 0).map(b -> b.getProduct().getId()).distinct().count();
        long low = rows.stream().filter(b -> b.getQuantity().compareTo(BigDecimal.ZERO) > 0 && b.getQuantity().compareTo(new BigDecimal("5")) <= 0).count();
        return new SummaryResponse(tracked, low, warehouses.count(), total);
    }

    private MovementResponse toMovement(StockMovementEntity m) {
        return new MovementResponse(m.getId(), m.getProduct().getId(), m.getProduct().getName(), m.getProduct().getSku(),
            m.getWarehouse().getId(), m.getWarehouse().getName(), m.getMovementType(), m.getQuantity(),
            m.getQuantityBefore(), m.getQuantityAfter(), m.getReason(), m.getReferenceNumber(), m.getCreatedAt());
    }
}
