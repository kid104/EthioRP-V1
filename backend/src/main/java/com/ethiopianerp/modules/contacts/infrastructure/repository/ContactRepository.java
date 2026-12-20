package com.ethiopianerp.modules.contacts.infrastructure.repository;
import com.ethiopianerp.modules.contacts.infrastructure.entity.ContactEntity;
import org.springframework.data.jpa.repository.JpaRepository;
public interface ContactRepository extends JpaRepository<ContactEntity, Long> {}
