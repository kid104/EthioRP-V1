package com.ethiopianerp.modules.modulemanagement.infrastructure.repository;
import com.ethiopianerp.modules.modulemanagement.infrastructure.entity.ModuleEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.*;
public interface ModuleRepository extends JpaRepository<ModuleEntity,Long>{
 List<ModuleEntity> findByAvailableTrueOrderByDisplayOrderAsc();
 Optional<ModuleEntity> findByModuleKey(String moduleKey);
}
