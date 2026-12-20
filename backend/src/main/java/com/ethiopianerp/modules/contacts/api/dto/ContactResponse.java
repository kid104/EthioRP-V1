package com.ethiopianerp.modules.contacts.api.dto;
import java.time.LocalDateTime;
public record ContactResponse(Long id, String contactType, String name, String companyName, String email, String phone, String taxNumber, String address, String city, String notes, boolean active, LocalDateTime createdAt, LocalDateTime updatedAt) {}
