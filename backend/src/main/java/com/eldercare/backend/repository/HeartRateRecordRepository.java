package com.eldercare.backend.repository;

import com.eldercare.backend.entity.HeartRateRecord;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface HeartRateRecordRepository extends JpaRepository<HeartRateRecord, Long> {

    List<HeartRateRecord> findByElderlyIdOrderByRecordTimeDesc(Long elderlyId);

    HeartRateRecord findTop1ByElderlyIdOrderByRecordTimeDesc(Long elderlyId);
}
