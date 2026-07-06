package com.eldercare.backend.repository;

import com.eldercare.backend.entity.FallDetectionResult;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface FallDetectionResultRepository extends JpaRepository<FallDetectionResult, Long> {

    List<FallDetectionResult> findByElderlyIdOrderByCreatedTimeDesc(Long elderlyId);
}
