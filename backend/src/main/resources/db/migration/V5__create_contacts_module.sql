CREATE TABLE contacts (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    contact_type VARCHAR(20) NOT NULL,
    name VARCHAR(160) NOT NULL,
    company_name VARCHAR(160) NULL,
    email VARCHAR(160) NULL,
    phone VARCHAR(40) NULL,
    tax_number VARCHAR(60) NULL,
    address VARCHAR(600) NULL,
    city VARCHAR(100) NULL,
    notes TEXT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_contacts_type CHECK (contact_type IN ('CUSTOMER','SUPPLIER','BOTH')),
    INDEX idx_contacts_name (name),
    INDEX idx_contacts_type_active (contact_type, active),
    INDEX idx_contacts_email (email)
) ENGINE=InnoDB;
