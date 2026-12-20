package com.ethiopianerp.modules.modulemanagement.infrastructure.repository;
import com.ethiopianerp.modules.modulemanagement.infrastructure.entity.ModuleActivationEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.*;
public interface ModuleActivationRepository extends JpaRepository<ModuleActivationEntity,Long>{
 List<ModuleActivationEntity> findAllByOrderByModuleDisplayOrderAsc();
 Optional<ModuleActivationEntity> findByModuleModuleKey(String moduleKey);
 boolean existsByModuleModuleKeyAndActiveTrue(String moduleKey);
}
