package com.eldercare.backend.repository;

import com.eldercare.backend.entity.HelpRequest;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface HelpRequestRepository extends JpaRepository<HelpRequest, Long> {

    List<HelpRequest> findByElderlyIdOrderByRequestTimeDesc(Long elderlyId);

    List<HelpRequest> findAllByOrderByRequestTimeDesc();
}
