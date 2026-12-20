package com.ethiopianerp.modules.contacts.application;

import com.ethiopianerp.modules.contacts.api.dto.*;
import com.ethiopianerp.modules.contacts.infrastructure.entity.ContactEntity;
import com.ethiopianerp.modules.contacts.infrastructure.repository.ContactRepository;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.*;

@Service @Transactional
public class ContactService {
 private final ContactRepository repository;
 public ContactService(ContactRepository repository){this.repository=repository;}
 public ContactResponse create(ContactRequest r){ContactEntity e=new ContactEntity(); apply(e,r); return response(repository.save(e));}
 public ContactResponse update(Long id, ContactRequest r){ContactEntity e=get(id); apply(e,r); return response(repository.save(e));}
 @Transactional(readOnly=true) public ContactResponse getById(Long id){return response(get(id));}
 @Transactional(readOnly=true) public List<ContactResponse> list(String search,String type,Boolean active){
  String q=search==null?"":search.trim().toLowerCase(Locale.ROOT); String t=type==null?"":type.trim().toUpperCase(Locale.ROOT);
  return repository.findAll(Sort.by(Sort.Direction.DESC,"createdAt")).stream()
   .filter(c->q.isEmpty() || contains(c.getName(),q)||contains(c.getCompanyName(),q)||contains(c.getEmail(),q)||contains(c.getPhone(),q)||contains(c.getTaxNumber(),q))
   .filter(c->t.isEmpty() || c.getContactType().equals(t) || c.getContactType().equals("BOTH"))
   .filter(c->active==null || c.isActive()==active).map(this::response).toList();
 }
 public ContactResponse setActive(Long id,boolean active){ContactEntity e=get(id);e.setActive(active);return response(repository.save(e));}
 private void apply(ContactEntity e,ContactRequest r){String type=r.contactType().trim().toUpperCase(Locale.ROOT);if(!Set.of("CUSTOMER","SUPPLIER","BOTH").contains(type))throw new IllegalArgumentException("Contact type must be CUSTOMER, SUPPLIER or BOTH.");e.setName(r.name().trim());e.setContactType(type);e.setCompanyName(clean(r.companyName()));e.setEmail(clean(r.email()));e.setPhone(clean(r.phone()));e.setTaxNumber(clean(r.taxNumber()));e.setAddress(clean(r.address()));e.setCity(clean(r.city()));e.setNotes(clean(r.notes()));}
 private String clean(String s){return s==null||s.isBlank()?null:s.trim();} private boolean contains(String s,String q){return s!=null&&s.toLowerCase(Locale.ROOT).contains(q);}
 private ContactEntity get(Long id){return repository.findById(id).orElseThrow(()->new IllegalArgumentException("Contact not found."));}
 private ContactResponse response(ContactEntity e){return new ContactResponse(e.getId(),e.getContactType(),e.getName(),e.getCompanyName(),e.getEmail(),e.getPhone(),e.getTaxNumber(),e.getAddress(),e.getCity(),e.getNotes(),e.isActive(),e.getCreatedAt(),e.getUpdatedAt());}
}
