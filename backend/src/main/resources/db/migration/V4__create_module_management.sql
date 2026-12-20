-- Module catalogue
CREATE TABLE modules (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    module_key VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    is_core BOOLEAN NOT NULL DEFAULT FALSE,
    available BOOLEAN NOT NULL DEFAULT TRUE,
    display_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Activation settings for the current organization
CREATE TABLE module_activation (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    module_id BIGINT NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT FALSE,
    activated_at TIMESTAMP NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_module_activation_module
        FOREIGN KEY (module_id) REFERENCES modules(id)
);

-- Register available modules
INSERT INTO modules
(module_key, name, description, is_core, available, display_order)
VALUES
('dashboard', 'Dashboard', 'Business overview and key information', TRUE, TRUE, 1),
('products', 'Products', 'Products, services and categories', FALSE, TRUE, 2),
('inventory', 'Inventory', 'Stock, warehouses and stock operations', FALSE, TRUE, 3),
('sales', 'Sales', 'Quotations, orders and customer sales', FALSE, TRUE, 4),
('purchases', 'Purchases', 'Purchase orders and supplier transactions', FALSE, TRUE, 5),
('contacts', 'Contacts', 'Customers and suppliers', FALSE, TRUE, 6),
('accounting', 'Accounting', 'Invoices, payments and financial records', FALSE, TRUE, 7),
('employees', 'Employees', 'Employee information and HR management', FALSE, TRUE, 8);

-- Preserve the initial activation choices in your Flutter application
INSERT INTO module_activation (module_id, is_active, activated_at)
SELECT id,
       CASE
           WHEN module_key IN (
               'dashboard',
               'products',
               'inventory',
               'sales',
               'purchases',
               'contacts'
           ) THEN TRUE
           ELSE FALSE
       END,
       CASE
           WHEN module_key IN (
               'dashboard',
               'products',
               'inventory',
               'sales',
               'purchases',
               'contacts'
           ) THEN CURRENT_TIMESTAMP
           ELSE NULL
       END
FROM modules;