package com.ethiopianerp.modules.inventory.infrastructure.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "warehouses")
public class WarehouseEntity {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false, unique = true, length = 120) private String name;
    @Column(nullable = false, unique = true, length = 40) private String code;
    @Column(length = 500) private String address;
    @Column(nullable = false) private boolean active = true;
    @Column(name = "created_at", updatable = false) private LocalDateTime createdAt;
    @PrePersist void onCreate() { createdAt = LocalDateTime.now(); }
    public Long getId() { return id; }
    public String getName() { return name; }
    public void setName(String v) { name = v; }
    public String getCode() { return code; }
    public void setCode(String v) { code = v; }
    public String getAddress() { return address; }
    public void setAddress(String v) { address = v; }
    public boolean isActive() { return active; }
    public void setActive(boolean v) { active = v; }
}
