package com.eldercare.backend.repository;

import com.eldercare.backend.entity.AlertRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface AlertRecordRepository extends JpaRepository<AlertRecord, Long> {

    @Query("SELECT a FROM AlertRecord a WHERE "
            + "(:elderlyId IS NULL OR a.elderlyId = :elderlyId) AND "
            + "(:alertType IS NULL OR a.alertType = :alertType) AND "
            + "(:status IS NULL OR a.status = :status) "
            + "ORDER BY a.triggerTime DESC")
    List<AlertRecord> search(@Param("elderlyId") Long elderlyId,
                             @Param("alertType") String alertType,
                             @Param("status") String status);

    long countByElderlyIdAndStatus(Long elderlyId, String status);

    long countByStatus(String status);
}
