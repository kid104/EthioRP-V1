CREATE TABLE product_categories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(500),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE units_of_measure (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    abbreviation VARCHAR(20) NOT NULL UNIQUE,
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE products (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    sku VARCHAR(80) NOT NULL UNIQUE,
    barcode VARCHAR(100) UNIQUE,
    description TEXT,
    product_type VARCHAR(20) NOT NULL,
    category_id BIGINT,
    unit_id BIGINT NOT NULL,
    cost_price DECIMAL(15,2) NOT NULL DEFAULT 0,
    selling_price DECIMAL(15,2) NOT NULL DEFAULT 0,
    image_url VARCHAR(1000),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES product_categories(id),
    CONSTRAINT fk_product_unit FOREIGN KEY (unit_id) REFERENCES units_of_measure(id),
    CONSTRAINT chk_product_type CHECK (product_type IN ('GOODS', 'SERVICE')),
    CONSTRAINT chk_product_cost CHECK (cost_price >= 0),
    CONSTRAINT chk_product_selling CHECK (selling_price >= 0)
);

CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_active ON products(active);
CREATE INDEX idx_products_type ON products(product_type);

INSERT INTO units_of_measure (name, abbreviation) VALUES
('Piece', 'pcs'), ('Kilogram', 'kg'), ('Gram', 'g'), ('Liter', 'L'),
('Milliliter', 'mL'), ('Meter', 'm'), ('Box', 'box'), ('Service', 'service');

INSERT INTO product_categories (name, description) VALUES
('General', 'General products'), ('Raw Materials', 'Raw materials and inputs'),
('Finished Goods', 'Finished products'), ('Services', 'Business services');
