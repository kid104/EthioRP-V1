package com.ethiopianerp.modules.modulemanagement.api.dto;
import java.time.LocalDateTime;
public record ModuleResponse(String id,String name,String description,boolean core,boolean active,int displayOrder,LocalDateTime activatedAt) {}
