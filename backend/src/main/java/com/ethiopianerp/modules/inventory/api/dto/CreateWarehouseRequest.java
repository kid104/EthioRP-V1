package com.ethiopianerp.modules.inventory.api.dto;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
public record CreateWarehouseRequest(
    @NotBlank @Size(max=120) String name,
    @NotBlank @Size(max=40) String code,
    @Size(max=500) String address
) {}
