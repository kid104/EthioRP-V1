package com.ethiopianerp.modules.contacts.api;
import com.ethiopianerp.modules.contacts.api.dto.*;
import com.ethiopianerp.modules.contacts.application.ContactService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController @RequestMapping("/api/v1/contacts")
public class ContactController {
 private final ContactService service; public ContactController(ContactService service){this.service=service;}
 @PostMapping @ResponseStatus(HttpStatus.CREATED) public ContactResponse create(@Valid @RequestBody ContactRequest r){return service.create(r);}
 @GetMapping public List<ContactResponse> list(@RequestParam(required=false) String search,@RequestParam(required=false) String type,@RequestParam(required=false) Boolean active){return service.list(search,type,active);}
 @GetMapping("/{id}") public ContactResponse get(@PathVariable Long id){return service.getById(id);}
 @PutMapping("/{id}") public ContactResponse update(@PathVariable Long id,@Valid @RequestBody ContactRequest r){return service.update(id,r);}
 @PatchMapping("/{id}/archive") public ContactResponse archive(@PathVariable Long id){return service.setActive(id,false);}
 @PatchMapping("/{id}/activate") public ContactResponse activate(@PathVariable Long id){return service.setActive(id,true);}
}
