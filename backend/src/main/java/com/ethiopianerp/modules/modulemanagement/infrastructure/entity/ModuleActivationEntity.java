package com.ethiopianerp.modules.modulemanagement.infrastructure.entity;
import jakarta.persistence.*;
import java.time.LocalDateTime;
@Entity @Table(name="module_activation")
public class ModuleActivationEntity {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @OneToOne(fetch=FetchType.LAZY,optional=false) @JoinColumn(name="module_id",nullable=false,unique=true) private ModuleEntity module;
 @Column(name="is_active",nullable=false) private boolean active;
 @Column(name="activated_at") private LocalDateTime activatedAt;
 @Column(name="updated_at") private LocalDateTime updatedAt;
 @PrePersist void onCreate(){updatedAt=LocalDateTime.now();if(active&&activatedAt==null)activatedAt=LocalDateTime.now();}
 @PreUpdate void onUpdate(){updatedAt=LocalDateTime.now();}
 public Long getId(){return id;} public ModuleEntity getModule(){return module;}
 public boolean isActive(){return active;} public LocalDateTime getActivatedAt(){return activatedAt;}
 public void setActive(boolean value){active=value;activatedAt=value?LocalDateTime.now():null;}
}
