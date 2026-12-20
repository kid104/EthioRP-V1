package com.ethiopianerp.modules.contacts.infrastructure.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "contacts")
public class ContactEntity {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id;
    @Column(name="contact_type", nullable=false, length=20) private String contactType;
    @Column(nullable=false, length=160) private String name;
    @Column(name="company_name", length=160) private String companyName;
    @Column(length=160) private String email;
    @Column(length=40) private String phone;
    @Column(name="tax_number", length=60) private String taxNumber;
    @Column(length=600) private String address;
    @Column(length=100) private String city;
    @Column(columnDefinition="TEXT") private String notes;
    @Column(nullable=false) private boolean active = true;
    @Column(name="created_at", insertable=false, updatable=false) private LocalDateTime createdAt;
    @Column(name="updated_at", insertable=false, updatable=false) private LocalDateTime updatedAt;
    public Long getId(){return id;} public String getContactType(){return contactType;} public void setContactType(String v){contactType=v;}
    public String getName(){return name;} public void setName(String v){name=v;} public String getCompanyName(){return companyName;} public void setCompanyName(String v){companyName=v;}
    public String getEmail(){return email;} public void setEmail(String v){email=v;} public String getPhone(){return phone;} public void setPhone(String v){phone=v;}
    public String getTaxNumber(){return taxNumber;} public void setTaxNumber(String v){taxNumber=v;} public String getAddress(){return address;} public void setAddress(String v){address=v;}
    public String getCity(){return city;} public void setCity(String v){city=v;} public String getNotes(){return notes;} public void setNotes(String v){notes=v;}
    public boolean isActive(){return active;} public void setActive(boolean v){active=v;} public LocalDateTime getCreatedAt(){return createdAt;} public LocalDateTime getUpdatedAt(){return updatedAt;}
}
