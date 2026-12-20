package com.ethiopianerp.modules.contacts.api.dto;
import jakarta.validation.constraints.*;
public record ContactRequest(
 @NotBlank @Size(max=160) String name,
 @NotBlank @Pattern(regexp="CUSTOMER|SUPPLIER|BOTH", flags=Pattern.Flag.CASE_INSENSITIVE) String contactType,
 @Size(max=160) @Email String email,
 @Size(max=40) String phone,
 @Size(max=160) String companyName,
 @Size(max=60) String taxNumber,
 @Size(max=600) String address,
 @Size(max=100) String city,
 String notes
) {}
