package com.eldercare.backend.repository;

import com.eldercare.backend.entity.FamilyBind;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface FamilyBindRepository extends JpaRepository<FamilyBind, Long> {

    List<FamilyBind> findByElderlyId(Long elderlyId);
}
