package com.ethiopianerp.modules.modulemanagement.api;
import com.ethiopianerp.modules.modulemanagement.api.dto.ModuleResponse;
import com.ethiopianerp.modules.modulemanagement.application.ModuleService;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController @RequestMapping("/api/v1/modules")
public class ModuleController {
 private final ModuleService service;
 public ModuleController(ModuleService service){this.service=service;}
 @GetMapping public List<ModuleResponse> all(){return service.getAllModules();}
 @GetMapping("/active") public List<ModuleResponse> active(){return service.getActiveModules();}
 @PatchMapping("/{key}/activate") public ModuleResponse activate(@PathVariable String key){return service.activate(key);}
 @PatchMapping("/{key}/deactivate") public ModuleResponse deactivate(@PathVariable String key){return service.deactivate(key);}
}
