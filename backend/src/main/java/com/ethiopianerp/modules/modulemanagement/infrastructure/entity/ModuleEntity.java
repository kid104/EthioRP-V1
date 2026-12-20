package com.ethiopianerp.modules.modulemanagement.infrastructure.entity;
import jakarta.persistence.*;
@Entity @Table(name="modules")
public class ModuleEntity {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="module_key",nullable=false,unique=true,length=50) private String moduleKey;
 @Column(nullable=false,length=100) private String name;
 @Column(length=500) private String description;
 @Column(name="is_core",nullable=false) private boolean core;
 @Column(nullable=false) private boolean available;
 @Column(name="display_order",nullable=false) private int displayOrder;
 public Long getId(){return id;} public String getModuleKey(){return moduleKey;}
 public String getName(){return name;} public String getDescription(){return description;}
 public boolean isCore(){return core;} public boolean isAvailable(){return available;}
 public int getDisplayOrder(){return displayOrder;}
}
