package com.ethiopianerp.modules.modulemanagement.application;
import com.ethiopianerp.modules.modulemanagement.api.dto.ModuleResponse;
import com.ethiopianerp.modules.modulemanagement.infrastructure.entity.*;
import com.ethiopianerp.modules.modulemanagement.infrastructure.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
@Service @Transactional
public class ModuleService {
 private final ModuleActivationRepository activations;
 public ModuleService(ModuleRepository modules,ModuleActivationRepository activations){this.activations=activations;}
 @Transactional(readOnly=true) public List<ModuleResponse> getAllModules(){return activations.findAllByOrderByModuleDisplayOrderAsc().stream().filter(a->a.getModule().isAvailable()).map(this::toResponse).toList();}
 @Transactional(readOnly=true) public List<ModuleResponse> getActiveModules(){return activations.findAllByOrderByModuleDisplayOrderAsc().stream().filter(a->a.getModule().isAvailable()&&a.isActive()).map(this::toResponse).toList();}
 public ModuleResponse activate(String key){ModuleActivationEntity a=get(key);if(!a.getModule().isAvailable())throw new IllegalArgumentException("This module is not available.");a.setActive(true);return toResponse(activations.save(a));}
 public ModuleResponse deactivate(String key){ModuleActivationEntity a=get(key);if(a.getModule().isCore())throw new IllegalArgumentException("Core modules cannot be deactivated.");a.setActive(false);return toResponse(activations.save(a));}
 @Transactional(readOnly=true) public boolean isModuleActive(String key){return activations.existsByModuleModuleKeyAndActiveTrue(key);}
 private ModuleActivationEntity get(String key){return activations.findByModuleModuleKey(key).orElseThrow(()->new IllegalArgumentException("Module not found: "+key));}
 private ModuleResponse toResponse(ModuleActivationEntity a){ModuleEntity m=a.getModule();return new ModuleResponse(m.getModuleKey(),m.getName(),m.getDescription(),m.isCore(),a.isActive(),m.getDisplayOrder(),a.getActivatedAt());}
}
