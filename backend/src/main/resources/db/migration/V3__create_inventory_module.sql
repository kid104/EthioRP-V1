CREATE TABLE warehouses (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    code VARCHAR(40) NOT NULL,
    address VARCHAR(500) NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_warehouses_code UNIQUE (code),
    CONSTRAINT uk_warehouses_name UNIQUE (name)
) ENGINE=InnoDB;

CREATE TABLE stock_balances (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    quantity DECIMAL(18,3) NOT NULL DEFAULT 0,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uk_stock_product_warehouse UNIQUE (product_id, warehouse_id),
    CONSTRAINT fk_stock_balance_product FOREIGN KEY (product_id) REFERENCES products(id),
    CONSTRAINT fk_stock_balance_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses(id),
    CONSTRAINT chk_stock_balance_nonnegative CHECK (quantity >= 0)
) ENGINE=InnoDB;

CREATE TABLE stock_movements (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    movement_type VARCHAR(20) NOT NULL,
    quantity DECIMAL(18,3) NOT NULL,
    quantity_before DECIMAL(18,3) NOT NULL,
    quantity_after DECIMAL(18,3) NOT NULL,
    reason VARCHAR(500) NULL,
    reference_number VARCHAR(100) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_stock_movement_product FOREIGN KEY (product_id) REFERENCES products(id),
    CONSTRAINT fk_stock_movement_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses(id),
    INDEX idx_stock_movement_created_at (created_at),
    INDEX idx_stock_movement_product (product_id),
    INDEX idx_stock_movement_warehouse (warehouse_id)
) ENGINE=InnoDB;

INSERT INTO warehouses (name, code, address, active)
VALUES ('Main Warehouse', 'MAIN', 'Default warehouse', TRUE);
