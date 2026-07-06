package com.eldercare.backend.repository;

import com.eldercare.backend.entity.Elderly;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ElderlyRepository extends JpaRepository<Elderly, Long> {
}
